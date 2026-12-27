#!/usr/bin/env python3
"""Report GitHub Actions p50/p95 timings, queue/setup/exec breakdown, and Perfetto traces."""

# pylint: disable=invalid-name

import argparse
import json
import os
import subprocess
import sys
from collections import defaultdict
from datetime import datetime
from pathlib import Path
from typing import Any

BUDGETS_SECONDS: dict[str, float] = {
    "Lint": 30.0,
    "Kubernetes validation": 45.0,
    "Kubernetes rendered diff": 30.0,
    "OpenTofu validation": 25.0,
    "gitleaks": 20.0,
}

SETUP_STEP_PREFIXES = (
    "Set up job",
    "Checkout",
    "Run actions/checkout",
    "Set up ",
    "Configure ",
    "Restore ",
    "Install ",
    "Download ",
    "Pull ",
    "Resolve ",
)

POST_STEP_PREFIXES = (
    "Post ",
    "Complete job",
    "Save ",
)


def parse_ts(value: str | None) -> float | None:
    """Parse an ISO 8601 timestamp into epoch seconds."""
    if not value:
        return None
    return datetime.fromisoformat(value.replace("Z", "+00:00")).timestamp()


def percentile(values: list[float], pct: int) -> float:
    """Return nearest-rank percentile for a non-empty list of floats."""
    ordered = sorted(values)
    index = min(len(ordered) - 1, round((pct / 100.0) * (len(ordered) - 1)))
    return ordered[index]


def run_gh_json(args: list[str]) -> Any:
    """Invoke gh CLI and parse JSON output with pager disabled."""
    env = os.environ.copy()
    env["GH_PAGER"] = "cat"
    result = subprocess.run(
        ["gh", *args],
        check=True,
        capture_output=True,
        text=True,
        env=env,
    )
    return json.loads(result.stdout)


def classify_step(name: str) -> str:
    """Classify a GitHub Actions step into setup, teardown, or execution."""
    if any(name.startswith(prefix) for prefix in POST_STEP_PREFIXES):
        return "teardown"
    if any(name.startswith(prefix) for prefix in SETUP_STEP_PREFIXES):
        return "setup"
    return "execution"


def build_trace(runs: list[dict[str, Any]], details: dict[int, dict[str, Any]]) -> dict:
    """Build a Perfetto-compatible Chrome Trace Event JSON payload."""
    events: list[dict[str, Any]] = []
    min_ts: float | None = None

    for run in runs:
        t0 = parse_ts(run.get("createdAt"))
        if t0 is not None and (min_ts is None or t0 < min_ts):
            min_ts = t0

    origin = min_ts or 0.0

    for run in runs:
        run_id = run["databaseId"]
        wf_name = run["workflowName"]
        run_start = parse_ts(run.get("createdAt"))
        run_end = parse_ts(run.get("updatedAt"))
        if run_start is not None and run_end is not None and run_end >= run_start:
            events.append(
                {
                    "name": f"{wf_name} ({run.get('event', '')})",
                    "cat": "workflow",
                    "ph": "X",
                    "ts": (run_start - origin) * 1_000_000,
                    "dur": (run_end - run_start) * 1_000_000,
                    "pid": run_id,
                    "tid": 0,
                    "args": {
                        "workflow": wf_name,
                        "event": run.get("event"),
                        "branch": run.get("headBranch"),
                        "conclusion": run.get("conclusion"),
                    },
                }
            )

        detail = details.get(run_id, {})
        for job_idx, job in enumerate(detail.get("jobs", []), start=1):
            job_start = parse_ts(job.get("startedAt"))
            job_end = parse_ts(job.get("completedAt"))
            if job_start is not None and job_end is not None and job_end >= job_start:
                events.append(
                    {
                        "name": job.get("name", f"job-{job_idx}"),
                        "cat": "job",
                        "ph": "X",
                        "ts": (job_start - origin) * 1_000_000,
                        "dur": (job_end - job_start) * 1_000_000,
                        "pid": run_id,
                        "tid": job_idx,
                        "args": {"conclusion": job.get("conclusion")},
                    }
                )
            for step in job.get("steps", []):
                step_start = parse_ts(step.get("startedAt"))
                step_end = parse_ts(step.get("completedAt"))
                if (
                    step_start is not None
                    and step_end is not None
                    and step_end >= step_start
                ):
                    events.append(
                        {
                            "name": step.get("name", "step"),
                            "cat": classify_step(step.get("name", "")),
                            "ph": "X",
                            "ts": (step_start - origin) * 1_000_000,
                            "dur": (step_end - step_start) * 1_000_000,
                            "pid": run_id,
                            "tid": job_idx,
                            "args": {"conclusion": step.get("conclusion")},
                        }
                    )

    return {"traceEvents": events, "displayTimeUnit": "ms"}


def collect_metrics(
    runs: list[dict[str, Any]], details: dict[int, dict[str, Any]]
) -> tuple[
    dict[str, list[float]],
    dict[tuple[str, str], dict[str, list[float]]],
    list[float],
]:
    """Aggregate workflow durations, job breakdowns, and PR critical-path times."""
    wf_durations: dict[str, list[float]] = defaultdict(list)
    job_stats: dict[tuple[str, str], dict[str, list[float]]] = defaultdict(
        lambda: {"total": [], "queue": [], "setup": [], "execution": []}
    )
    pr_by_sha: dict[str, list[float]] = defaultdict(list)

    for run in runs:
        wf_name = run["workflowName"]
        run_created = parse_ts(run.get("createdAt"))
        run_updated = parse_ts(run.get("updatedAt"))
        if run_created is not None and run_updated is not None:
            duration = max(0.0, run_updated - run_created)
            wf_durations[wf_name].append(duration)
            if run.get("event") == "pull_request" and run.get("headSha"):
                pr_by_sha[run["headSha"]].append(duration)

        detail = details.get(run["databaseId"], {})
        for job in detail.get("jobs", []):
            job_start = parse_ts(job.get("startedAt"))
            job_end = parse_ts(job.get("completedAt"))
            if job_start is None or job_end is None:
                continue
            bucket = job_stats[(wf_name, job.get("name", "unknown"))]
            bucket["total"].append(max(0.0, job_end - job_start))
            if run_created is not None:
                bucket["queue"].append(max(0.0, job_start - run_created))

            setup_s = 0.0
            exec_s = 0.0
            for step in job.get("steps", []):
                st0 = parse_ts(step.get("startedAt"))
                st1 = parse_ts(step.get("completedAt"))
                if st0 is None or st1 is None:
                    continue
                dur = max(0.0, st1 - st0)
                phase = classify_step(step.get("name", ""))
                if phase == "setup":
                    setup_s += dur
                elif phase == "execution":
                    exec_s += dur
            bucket["setup"].append(setup_s)
            bucket["execution"].append(exec_s)

    pr_totals = [max(vals) for vals in pr_by_sha.values() if vals]
    return wf_durations, job_stats, pr_totals


def print_report(
    wf_durations: dict[str, list[float]],
    job_stats: dict[tuple[str, str], dict[str, list[float]]],
    pr_totals: list[float],
) -> int:
    """Print summary table and return non-zero if a workflow p95 exceeds budget."""
    budget_exceeded = False
    print("Workflow duration (push/PR -> completed):")
    for wf_name in sorted(wf_durations):
        vals = wf_durations[wf_name]
        p50 = percentile(vals, 50)
        p95 = percentile(vals, 95)
        budget = BUDGETS_SECONDS.get(wf_name)
        status = ""
        if budget is not None:
            if p95 > budget:
                status = f"  OVER BUDGET ({budget:.0f}s)"
                budget_exceeded = True
            else:
                status = f"  ok (<={budget:.0f}s)"
        print(
            f"  {wf_name:28s} n={len(vals):2d}  "
            f"p50={p50:5.1f}s  p95={p95:5.1f}s{status}"
        )

    print("\nJob breakdown (p50 seconds):")
    for (wf_name, job_name), stats in sorted(job_stats.items()):
        q50 = percentile(stats["queue"], 50) if stats["queue"] else 0.0
        s50 = percentile(stats["setup"], 50) if stats["setup"] else 0.0
        e50 = percentile(stats["execution"], 50) if stats["execution"] else 0.0
        t50 = percentile(stats["total"], 50) if stats["total"] else 0.0
        label = f"{wf_name} / {job_name}"
        print(
            f"  {label:56s} total={t50:5.1f}s  "
            f"queue={q50:4.1f}s  setup={s50:4.1f}s  exec={e50:4.1f}s"
        )

    if pr_totals:
        print(
            f"\nPR critical path (end-to-end): n={len(pr_totals)}  "
            f"p50={percentile(pr_totals, 50):.1f}s  "
            f"p95={percentile(pr_totals, 95):.1f}s"
        )

    return 1 if budget_exceeded else 0


def parse_args(argv: list[str]) -> argparse.Namespace:
    """Parse CLI arguments."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--limit",
        type=int,
        default=20,
        help="Number of recent completed runs to inspect (default: 20).",
    )
    parser.add_argument(
        "--pftrace",
        type=Path,
        help="Optional output path for a Perfetto-compatible trace JSON file.",
    )
    parser.add_argument(
        "--fail-on-budget",
        action="store_true",
        help="Exit non-zero when any workflow p95 exceeds its configured budget.",
    )
    return parser.parse_args(argv)


def main(argv: list[str]) -> int:
    """Fetch recent GitHub Actions runs, print metrics, and optionally write trace."""
    args = parse_args(argv)
    all_runs = run_gh_json(
        [
            "run",
            "list",
            "--limit",
            str(args.limit),
            "--json",
            "databaseId,workflowName,status,conclusion,event,createdAt,updatedAt,headBranch,headSha",
        ]
    )
    completed_runs = [
        r
        for r in all_runs
        if r.get("status") == "completed" and r.get("conclusion") == "success"
    ]
    if not completed_runs:
        print("No completed successful runs found.", file=sys.stderr)
        return 1

    details: dict[int, dict[str, Any]] = {}
    for run in completed_runs:
        run_id = run["databaseId"]
        details[run_id] = run_gh_json(["run", "view", str(run_id), "--json", "jobs"])

    wf_durations, job_stats, pr_totals = collect_metrics(completed_runs, details)
    budget_rc = print_report(wf_durations, job_stats, pr_totals)

    if args.pftrace is not None:
        args.pftrace.parent.mkdir(parents=True, exist_ok=True)
        trace = build_trace(completed_runs, details)
        args.pftrace.write_text(json.dumps(trace, indent=2) + "\n", encoding="utf-8")
        print(f"\nWrote Perfetto trace to {args.pftrace}")

    return budget_rc if args.fail_on_budget else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
