# Bootstrap

This repository keeps Day-0 intentionally small:

1. bootstrap Talos (`topf apply --auto-bootstrap`), then generate `talos/talosconfig` (`task talos:generate-talosconfig`) and fetch `talos/kubeconfig` (`task talos:kubeconfig`)
2. install the Cilium datapath directly before Argo CD (`apply-cilium-bootstrap`)
3. label one control-plane node for Argo CD bootstrap scheduling
4. install Argo CD core directly
5. apply the app-of-apps objects and hand Cilium ownership to the `cilium` Argo CD application
6. wait for Cilium CRDs, datapath readiness, and the Argo CD `cilium` application state
7. remove the temporary bootstrap label after Cilium is ready
8. restart Argo CD core so it re-schedules onto the normal node pool
9. print a post-bootstrap summary

## Prerequisites

- `kubectl` points at the target cluster (`talos/kubeconfig`)
- `kustomize`, `helm`, and `yq` are installed locally
- Argo CD bootstrap secrets are available locally at:
  - `argocd/secret.yaml.dec`

`argocd/secret.yaml.dec` is intentionally local-only and must not be committed.

## Commands

Use one control-plane node as the temporary bootstrap target. By default the tasks use `controlplane-01`.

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
task bootstrap:label-argocd-node BOOTSTRAP_NODE=controlplane-01
task bootstrap:apply-argocd-core
task bootstrap:apply-argocd-apps
task bootstrap:wait-cilium BOOTSTRAP_NODE=controlplane-01
task bootstrap:unlabel-argocd-node BOOTSTRAP_NODE=controlplane-01
task bootstrap:rebalance-argocd
task bootstrap:summary
```

## Why This Exists

Talos nodes using `cni: none` remain `NotReady` until Cilium is installed. Installing the Cilium datapath first (`apply-cilium-bootstrap`) brings the CNI and bootstrap node online so Gateway API and Argo CD workloads can start cleanly, then hands Cilium management over to Argo CD. The temporary bootstrap label and Argo CD control-plane tolerations still provide a fallback placement target during Day-0.

After the label is removed, `task bootstrap:rebalance-argocd` restarts the Argo CD core workloads so they are re-evaluated by the scheduler against the normal worker pool instead of simply staying where they first landed.

## Restoring data

Before bootstrapping over existing backups, follow [database restore](database-restore.md#restore-after-losing-the-whole-cluster).
