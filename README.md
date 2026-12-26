<div align="center">

[![Lint](https://github.com/nidr0x/k8s-gitops/actions/workflows/lint.yaml/badge.svg)](https://github.com/nidr0x/k8s-gitops/actions/workflows/lint.yaml)
[![Kubernetes validation](https://github.com/nidr0x/k8s-gitops/actions/workflows/kubernetes-validate.yaml/badge.svg)](https://github.com/nidr0x/k8s-gitops/actions/workflows/kubernetes-validate.yaml)
[![OpenTofu validation](https://github.com/nidr0x/k8s-gitops/actions/workflows/tofu-validate.yaml/badge.svg)](https://github.com/nidr0x/k8s-gitops/actions/workflows/tofu-validate.yaml)
[![gitleaks](https://github.com/nidr0x/k8s-gitops/actions/workflows/gitleaks.yaml/badge.svg)](https://github.com/nidr0x/k8s-gitops/actions/workflows/gitleaks.yaml)
![Internet connection check](https://healthchecks.io/b/2/3cb6473d-5f04-48aa-8047-4f52d83cdcb7.svg)

# 🏡 nidr0x Homelab

GitOps repository for my personal Kubernetes homelab running on [Talos](https://talos.dev) and [Proxmox](https://www.proxmox.com/en/), managed with [Argo CD](https://argoproj.github.io/cd/), [OpenTofu](https://opentofu.org/), and automated dependency updates via [Renovate](https://www.mend.io/renovate/).

[Purpose](#-purpose) • [Applications](#%EF%B8%8F-applications) • [Structure](#-repository-structure) • [Bootstrap](#-bootstrap--operations) • [Secrets & CI](#-secrets--ci) • [Architecture](#%EF%B8%8F-architecture) • [Public Services](#-public-services) • [Dependencies](#-external-cloud-dependencies) • [Roadmap](#%EF%B8%8F-roadmap) • [Commits](https://github.com/nidr0x/k8s-gitops/commits/master)

</div>

---

## 🧪 Purpose

The primary goal of this repository, beyond self-hosting services on my own infrastructure, is to continuously improve my skills, experiment with new technologies and methodologies, and apply this knowledge to real-world scenarios in my professional work.

## ⚙️ Applications

This inventory follows the application definitions in [`argocd/apps/`](argocd/apps/). Argo CD itself is bootstrapped from [`argocd/`](argocd/) and organizes manifests under the `everest` (platform) and `workloads` projects.

| Category                  | Applications                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| ------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Networking & Ingress**  | [Cilium](https://cilium.io/), [Gateway API](https://gateway-api.sigs.k8s.io/), [cloudflared](https://github.com/cloudflare/cloudflared), [External DNS](https://github.com/kubernetes-sigs/external-dns), [cert-manager](https://github.com/cert-manager/cert-manager)                                                                                                                                                                              |
| **DNS & Filtering**       | [TelltaleDNS](https://github.com/paimonsoror/telltaledns), [AdGuard Home](https://github.com/AdguardTeam/AdGuardHome), [Ferrous DNS](https://github.com/ferrous-dns/ferrous-dns), [Node Local DNS](https://kubernetes.io/docs/tasks/administer-cluster/nodelocaldns/)                                                                                                                                                                               |
| **Storage & Databases**   | [CloudNativePG](https://github.com/cloudnative-pg/cloudnative-pg) ([Barman Cloud](https://github.com/cloudnative-pg/plugin-barman-cloud)), [CSI Driver NFS](https://github.com/kubernetes-csi/csi-driver-nfs), [Proxmox CSI Plugin](https://github.com/sergelogvinov/proxmox-csi-plugin)                                                                                                                                                            |
| **Security & Secrets**    | [Pocket ID](https://github.com/pocket-id/pocket-id) ([Operator](https://github.com/aclerici38/pocket-id-operator)), [External Secrets](https://github.com/external-secrets/external-secrets), [Kyverno](https://kyverno.io/), [Secret Reloader](https://github.com/stakater/Reloader), [Kubelet Serving Cert Approver](https://github.com/alex1989hu/kubelet-serving-cert-approver)                                                                 |
| **Observability**         | [VictoriaMetrics K8s Stack](https://github.com/VictoriaMetrics/helm-charts/tree/master/charts/victoria-metrics-k8s-stack), [VictoriaLogs](https://github.com/VictoriaMetrics/VictoriaMetrics/tree/master/app/victorialogs), [Blackbox Exporter](https://github.com/prometheus/blackbox_exporter), [Metrics Server](https://github.com/kubernetes-sigs/metrics-server), [Node Problem Detector](https://github.com/kubernetes/node-problem-detector) |
| **Platform & Operations** | [Argo CD](https://github.com/argoproj/argo-cd), [Spegel](https://github.com/spegel-org/spegel), [Talos Backup](https://github.com/siderolabs/talos-backup)                                                                                                                                                                                                                                                                                          |
| **Workloads**             | [Feedloom](https://github.com/nidr0x/feedloom), [Home Assistant](https://github.com/home-assistant/docker), [Homebridge](https://homebridge.io/), [n8n](https://n8n.io/), [TeslaMate](https://github.com/teslamate-org/teslamate), [Transmission](https://github.com/transmission/transmission), [aMule](https://www.amule.org/), [Wallos](https://github.com/ellite/Wallos)                                                                        |

## 📁 Repository Structure

```text
.
├── .github/workflows/      # CI workflows (lint, kubernetes-validate, tofu-validate, gitleaks)
├── .taskfiles/             # Task runner modules included by Taskfile.yaml
├── argocd/                 # Argo CD bootstrap, projects, and app-of-apps definitions
│   └── apps/               # Child Application manifests
├── bootstrap/              # Day-0 bootstrap and database restore guides
├── kubernetes/
│   └── main/
│       └── apps/           # Application manifests, Helm values, and Kustomize overlays
├── opensre/                # External Alertmanager poller, healthcheck, and systemd units
├── talos/                  # Talos Linux configs (topf.yaml, shared, role, and per-node)
├── tofu/                   # OpenTofu modules for Cloudflare and Proxmox
│   ├── cloudflare/         # DNS, WAF, Zero Trust, zone settings, and Pages inventory
│   └── proxmox/            # VMs, storage, and network configuration
└── Taskfile.yaml           # Entrypoint for bootstrap, talos, kubernetes, tofu, and pre-commit tasks
```

## 🚀 Bootstrap & Operations

Day-0 and day-2 workflows are automated with [Task](https://taskfile.dev/) via [`Taskfile.yaml`](Taskfile.yaml):

```bash
# Full Talos + Cilium + Argo CD bootstrap
task bootstrap:e2e BOOTSTRAP_NODE=controlplane-01

# Argo CD handoff on an already bootstrapped Talos cluster
task bootstrap:argocd BOOTSTRAP_NODE=controlplane-01
```

- **Bootstrap guide**: [`bootstrap/README.md`](bootstrap/README.md)
- **Disaster recovery**: [`bootstrap/database-restore.md`](bootstrap/database-restore.md)
- **Infrastructure as Code**: Proxmox and Cloudflare resources are managed with OpenTofu under [`tofu/proxmox/`](tofu/proxmox/) and [`tofu/cloudflare/`](tofu/cloudflare/).
- **External alerting**: [`opensre/`](opensre/) runs an Alertmanager poller and systemd healthcheck outside the cluster to trigger investigations for newly firing `warning`/`critical` alerts.

## 🔐 Secrets & CI

- **Repository secrets**: Kubernetes `Secret` manifests are encrypted with [SOPS](https://github.com/getsops/sops) (PGP rules in [`.sops.yaml`](.sops.yaml)). A local pre-commit hook in [`.pre-commit-config.yaml`](.pre-commit-config.yaml) blocks unencrypted `Secret` manifests.
- **Runtime secrets**: [External Secrets](https://github.com/external-secrets/external-secrets) syncs runtime credentials from [Doppler](https://www.doppler.com/) into the cluster.
- **CI checks**: GitHub Actions runs Super-Linter (`lint.yaml`), Kubernetes/Argo CD manifest validation (`kubernetes-validate.yaml`), OpenTofu validation for `cloudflare` and `proxmox` (`tofu-validate.yaml`), and `gitleaks` (`gitleaks.yaml`).
- **Dependency updates**: Configured in [`renovate.json5`](renovate.json5).

## 🌐 Public Services

As part of my commitment to open-source communities, I offer the following public service:

- **DNS-over-HTTPS (DoH)**: `https://dns.crodri.com/dns-query`
  Powered by [TelltaleDNS](https://github.com/paimonsoror/telltaledns) and [Cloudflare](https://www.cloudflare.com). Configuration is available in [`values.yaml`](kubernetes/main/apps/telltaledns/values.yaml).

## 🏗️ Architecture

```mermaid
flowchart TB
    classDef external fill:#e0f2fe,stroke:#0284c7,stroke-width:1.5px,color:#0c4a6e
    classDef gitops fill:#ede9fe,stroke:#7c3aed,stroke-width:1.5px,color:#2e1065
    classDef infra fill:#fef3c7,stroke:#d97706,stroke-width:1.5px,color:#78350f
    classDef platform fill:#f1f5f9,stroke:#475569,stroke-width:1.2px,color:#0f172a
    classDef storage fill:#dcfce7,stroke:#16a34a,stroke-width:1.2px,color:#14532d
    classDef obs fill:#fce7f3,stroke:#db2777,stroke-width:1.2px,color:#831843
    classDef app fill:#ffffff,stroke:#64748b,stroke-width:1.2px,color:#0f172a

    subgraph EDGE["External & Control Plane"]
        U["Users & Clients"]:::external
        CF["Cloudflare (DNS · Tunnel · Zero Trust)"]:::external
        R2["Cloudflare R2 (Backups)"]:::external
        DOP["Doppler (Secrets)"]:::external
        GH["GitHub + Renovate + Actions"]:::gitops
        TOFU["OpenTofu (tofu/)"]:::gitops
    end

    subgraph INFRA["Homelab Infrastructure"]
        PVE["Proxmox VE Nodes"]:::infra
        TAL["Talos Linux Cluster"]:::infra
        PVE --> TAL
    end

    subgraph GITOPS["GitOps Reconciliation"]
        ARGO["Argo CD"]:::gitops
        ROOT["App-of-Apps (argocd/argocd-apps.yaml)"]:::gitops
        CHILD["Child Apps (argocd/apps/)"]:::gitops
        ARGO --> ROOT --> CHILD
    end

    subgraph NETSEC["Networking & Security"]
        CFLT["cloudflared"]:::platform
        GW["Gateway API + Cilium"]:::platform
        CERT["cert-manager + external-dns"]:::platform
        EXTS["External Secrets + Pocket ID + Kyverno"]:::platform
        CFLT --> GW
    end

    subgraph DATA["Storage & Databases"]
        PG["CloudNativePG + Barman"]:::storage
        PXC["Proxmox CSI (local-lvm / local-zfs)"]:::storage
        NFS["CSI Driver NFS (NAS)"]:::storage
    end

    subgraph OBS["Observability"]
        MON["VictoriaMetrics + VictoriaLogs + Grafana"]:::obs
    end

    subgraph APPS["Workloads"]
        APP_HOME["Home Assistant · Homebridge · TeslaMate"]:::app
        APP_UTIL["Feedloom · n8n · Wallos"]:::app
        APP_MEDIA["Transmission · aMule"]:::app
        APP_DNS["TelltaleDNS · AdGuard Home · Ferrous DNS"]:::app
    end

    U --> CF --> CFLT
    GH --> ARGO
    TOFU --> CF
    TOFU --> PVE
    DOP -.-> EXTS
    CHILD --> TAL
    TAL --> NETSEC
    TAL --> DATA
    TAL --> OBS
    GW --> APPS
    APPS --> PG
    APPS --> NFS
    APPS --> PXC
    PG --> R2
    MON -.-> TAL
```

## 🔗 External Cloud Dependencies

While most of my infrastructure and workloads are self-hosted, I rely on a few cloud services for chicken-and-egg scenarios and out-of-band availability:

| Service                                    | Use                                              | Cost                 |
| ------------------------------------------ | ------------------------------------------------ | -------------------- |
| [Cloudflare](https://www.cloudflare.com/)  | Domain, R2 (DB backups), Tunnels, and Zero Trust | ~$10/yr              |
| [GitHub](https://www.github.com/)          | Repository & CI/CD                               | Free                 |
| [Brevo](https://www.brevo.com/)            | SMTP email platform                              | Free (up to 300/day) |
| [ZeroSSL](https://www.zerossl.com/)        | SSL certificates via cert-manager                | Free                 |
| [Doppler](https://www.doppler.com/)        | Secrets management platform                      | Free                 |
| [healthchecks.io](https://healthchecks.io) | Internet connectivity monitoring                 | Free                 |

## 🗺️ Roadmap

- [ ] Move data-center workloads to VLAN 3 while keeping infrastructure management and Corosync on Trusted.
- [ ] Expand observability coverage with service-specific dashboards and alerts.
- [ ] Simplify the Argo CD bootstrap and sync/drift configuration.

<details>
<summary>Completed milestones</summary>

- [x] Establish the VictoriaMetrics, VictoriaLogs, and Grafana observability stack with dashboards and alerts.
- [x] Converge Argo CD application management on this repository's app-of-apps.
- [x] Define and deploy baseline app-scoped NetworkPolicies.
- [x] Extend NetworkPolicy coverage to remaining workloads and validate required traffic paths.
- [x] Create an architecture diagram.

</details>
