#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <repo-root> <out-dir>" >&2
    exit 1
fi

repo_root="$(cd "$1" && pwd)"
mkdir -p "$2"
out_dir="$(cd "$2" && pwd)"

mkdir -p "$out_dir/kustomize" "$out_dir/helm"

cd "$repo_root"

detect_jobs() {
    if [ -n "${RENDER_JOBS:-}" ]; then
        printf '%s\n' "$RENDER_JOBS"
    elif command -v nproc >/dev/null 2>&1; then
        nproc
    elif command -v sysctl >/dev/null 2>&1; then
        sysctl -n hw.ncpu
    else
        printf '4\n'
    fi
}

jobs="$(detect_jobs)"
KUBERNETES_VERSION="$(yq -r '.kubernetesVersion' talos/topf.yaml | sed 's/^v//')"

export OUT_DIR="$out_dir"
# shellcheck disable=SC2016
git ls-files 'kubernetes/**/kustomization.yaml' 'argocd/route/kustomization.yaml' |
    xargs -n1 dirname |
    sort |
    xargs -P "$jobs" -I{} bash -euo pipefail -c '
        dir="$1"
        kustomize build "$dir" >"$OUT_DIR/kustomize/${dir//\//_}.yaml"
    ' _ {}

helm_tmp="$(mktemp -d)"
trap 'rm -rf "$helm_tmp"' EXIT
helm_cache_root="${HELM_CACHE_HOME:-$helm_tmp/cache}"
mkdir -p "$helm_cache_root" "$helm_tmp/jobs"

job_idx=0
for f in argocd/apps/*.yaml argocd/setup/argocd.yaml; do
    [ -f "$f" ] || continue
    app="$(yq -r '.metadata.name // ""' "$f")"
    ns="$(yq -r '.spec.destination.namespace // "default"' "$f")"
    count="$(yq -r '(.spec.sources // []) | length' "$f")"
    for ((i = 0; i < count; i++)); do
        chart="$(yq -r ".spec.sources[$i].chart // \"\"" "$f")"
        [ -n "$chart" ] || continue
        repo="$(yq -r ".spec.sources[$i].repoURL" "$f")"
        ver="$(yq -r ".spec.sources[$i].targetRevision" "$f")"
        rel="$(yq -r ".spec.sources[$i].helm.releaseName // \"\"" "$f")"
        [ -n "$rel" ] || rel="$app"

        args=(template "$rel")
        if [[ "$repo" == http://* || "$repo" == https://* ]]; then
            args+=("$chart" --repo "$repo")
        else
            args+=("oci://${repo%/}/$chart")
        fi
        args+=(--version "$ver" --namespace "$ns" --kube-version "$KUBERNETES_VERSION" --skip-tests)

        while IFS= read -r vf; do
            [ -n "$vf" ] || continue
            vf="${vf#\$nidr0x-k8s-gitops/}"
            args+=(-f "$vf")
        done < <(yq -r ".spec.sources[$i].helm.valueFiles[]? // \"\"" "$f")

        while IFS= read -r kv; do
            [ -n "$kv" ] || continue
            args+=(--set "$kv")
        done < <(yq -r '.spec.sources['"$i"'].helm.parameters[]? | "\(.name)=\(.value)"' "$f")

        chart_id="${app}-${i}"
        job_file="$helm_tmp/jobs/$(printf '%04d' "$job_idx").job"
        printf '%s\0' "$chart_id" "${args[@]}" >"$job_file"
        job_idx=$((job_idx + 1))
    done
done

if [ "$job_idx" -gt 0 ]; then
    export HELM_CACHE_ROOT="$helm_cache_root"
    export HELM_TMP_ROOT="$helm_tmp"
    # shellcheck disable=SC2016
    find "$helm_tmp/jobs" -name '*.job' -print0 |
        sort -z |
        xargs -0 -P "$jobs" -I{} bash -euo pipefail -c '
            job_file="$1"
            args=()
            while IFS= read -r -d "" item; do
                args+=("$item")
            done <"$job_file"
            chart_id="${args[0]}"
            helm_args=("${args[@]:1}")
            out_file="$OUT_DIR/helm/${chart_id}.yaml"
            # Isolate cache/config/data per chart so parallel renders never race
            # while still reusing cached chart archives across CI runs.
            export HELM_CACHE_HOME="$HELM_CACHE_ROOT/charts/$chart_id"
            export HELM_CONFIG_HOME="$HELM_TMP_ROOT/config/$chart_id"
            export HELM_DATA_HOME="$HELM_TMP_ROOT/data/$chart_id"
            mkdir -p "$HELM_CACHE_HOME" "$HELM_CONFIG_HOME" "$HELM_DATA_HOME"

            for attempt in 1 2 3; do
                if helm "${helm_args[@]}" >"${out_file}.tmp"; then
                    mv "${out_file}.tmp" "$out_file"
                    exit 0
                fi
                rm -f "${out_file}.tmp"
                if [ "$attempt" -lt 3 ]; then
                    echo "helm template $chart_id failed (attempt $attempt/3); retrying..." >&2
                    sleep $((attempt * 3))
                fi
            done
            exit 1
        ' _ {}
fi
