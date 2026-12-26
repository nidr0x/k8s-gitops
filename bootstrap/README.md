# Bootstrap

This repository keeps Day-0 intentionally small:

1. bootstrap Talos (`topf apply --auto-bootstrap`), then generate `talos/talosconfig` (`task talos:generate-talosconfig`) and fetch `talos/kubeconfig` (`task talos:kubeconfig`)
2. install the Cilium datapath directly before Argo CD (`apply-cilium-bootstrap`)
3. install Argo CD core directly with Helm using the version from `argocd/setup/argocd.yaml`
4. apply the app-of-apps objects and hand Cilium ownership to the `cilium` Argo CD application
5. wait for Cilium CRDs, datapath readiness, and the Argo CD `cilium` application state
6. print a post-bootstrap summary

## Prerequisites

- `kubectl` points at the target cluster (`talos/kubeconfig`)
- `helm` and `yq` are installed locally
- Argo CD bootstrap secrets are available locally at:
  - `argocd/secret.yaml.dec`

`argocd/secret.yaml.dec` is intentionally local-only and must not be committed.

## Commands

By default the tasks use `controlplane-01` as `BOOTSTRAP_NODE`.

Full Talos + Argo bootstrap (`task bootstrap:e2e` relies on `topf apply --auto-bootstrap` to bootstrap etcd without a separate manual `talosctl bootstrap` call):

```bash
task bootstrap:e2e BOOTSTRAP_NODE=controlplane-01
```

Argo-only handoff after Talos is already bootstrapped:

```bash
task bootstrap:argocd BOOTSTRAP_NODE=controlplane-01
```

If you want to run the steps individually:

```bash
task bootstrap:apply-cilium-bootstrap BOOTSTRAP_NODE=controlplane-01
task bootstrap:apply-argocd-core
task bootstrap:apply-argocd-apps
task bootstrap:wait-cilium BOOTSTRAP_NODE=controlplane-01
task bootstrap:summary
```

## Why This Exists

Talos nodes using `cni: none` remain `NotReady` until Cilium is installed. Installing the Cilium datapath first (`apply-cilium-bootstrap`) brings the CNI and nodes online before Argo CD is installed, so Argo CD schedules directly onto the normal worker pool without temporary control-plane labels, tolerations, or a post-bootstrap rebalance.

## Restoring data

Before bootstrapping over existing backups, follow [database restore](database-restore.md#restore-after-losing-the-whole-cluster).
