<div align="center">

[![Super-Linter](https://github.com/nidr0x/k8s-gitops/actions/workflows/lint.yaml/badge.svg)](https://github.com/marketplace/actions/super-linter)
![Internet connection check](https://healthchecks.io/b/2/3cb6473d-5f04-48aa-8047-4f52d83cdcb7.svg)

# 🏡 nidr0x Homelab

GitOps repository for my personal Kubernetes homelab running on [Talos](https://talos.dev) and [Proxmox](https://www.proxmox.com/en/), managed with [Argo CD](https://argoproj.github.io/cd/) and automated dependency updates via [Renovate](https://www.mend.io/renovate/).

[Purpose](#-purpose) • [Applications](#%EF%B8%8F-applications) • [Architecture](#%EF%B8%8F-architecture) • [Public Services](#-public-services) • [Dependencies](#-external-cloud-dependencies) • [Roadmap](#%EF%B8%8F-roadmap)

</div>

---

## 🧪 Purpose

The primary goal of this repository, beyond self-hosting services on my own infrastructure, is to continuously improve my skills, experiment with new technologies and methodologies, and apply this knowledge to real-world scenarios in my professional work.

## ⚙️ Applications

This inventory follows the application definitions in [`argocd/apps/`](argocd/apps/). Argo CD itself is bootstrapped from [`argocd/`](argocd/).

| Category                  | Applications                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| ------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Networking & Ingress**  | [Cilium](https://cilium.io/), [Gateway API](https://gateway-api.sigs.k8s.io/), [cloudflared](https://github.com/cloudflare/cloudflared), [External DNS](https://github.com/kubernetes-sigs/external-dns), [cert-manager](https://github.com/cert-manager/cert-manager)                                                                                                                                                                              |
| **DNS & Filtering**       | [TelltaleDNS](https://github.com/paimonsoror/telltaledns), [AdGuard Home](https://github.com/AdguardTeam/AdGuardHome), [Ferrous DNS](https://github.com/ferrous-dns/ferrous-dns), [Node Local DNS](https://kubernetes.io/docs/tasks/administer-cluster/nodelocaldns/)                                                                                                                                                                               |
| **Storage & Databases**   | [CloudNativePG](https://github.com/cloudnative-pg/cloudnative-pg) ([Barman Cloud](https://github.com/cloudnative-pg/plugin-barman-cloud)), [CSI Driver NFS](https://github.com/kubernetes-csi/csi-driver-nfs), [Proxmox CSI Plugin](https://github.com/sergelogvinov/proxmox-csi-plugin)                                                                                                                                                            |
| **Security & Secrets**    | [Pocket ID](https://github.com/pocket-id/pocket-id), [External Secrets](https://github.com/external-secrets/external-secrets), [Kyverno](https://kyverno.io/), [Secret Reloader](https://github.com/stakater/Reloader), [Kubelet Serving Cert Approver](https://github.com/alex1989hu/kubelet-serving-cert-approver)                                                                                                                                |
| **Observability**         | [VictoriaMetrics K8s Stack](https://github.com/VictoriaMetrics/helm-charts/tree/master/charts/victoria-metrics-k8s-stack), [VictoriaLogs](https://github.com/VictoriaMetrics/VictoriaMetrics/tree/master/app/victorialogs), [Blackbox Exporter](https://github.com/prometheus/blackbox_exporter), [Metrics Server](https://github.com/kubernetes-sigs/metrics-server), [Node Problem Detector](https://github.com/kubernetes/node-problem-detector) |
| **Platform & Operations** | [Argo CD](https://github.com/argoproj/argo-cd), [Spegel](https://github.com/spegel-org/spegel), [Talos Backup](https://github.com/siderolabs/talos-backup)                                                                                                                                                                                                                                                                                          |
| **Workloads**             | [Feedloom](https://github.com/nidr0x/feedloom), [Home Assistant](https://github.com/home-assistant/docker), [Homebridge](https://homebridge.io/), [n8n](https://n8n.io/), [TeslaMate](https://github.com/teslamate-org/teslamate), [Transmission](https://github.com/transmission/transmission), [aMule](https://www.amule.org/), [Wallos](https://github.com/ellite/Wallos)                                                                        |

## 📁 Repository Structure

```text
.
├── argocd/                 # Argo CD bootstrap & app-of-apps definitions
│   └── apps/               # Child Application manifests
└── kubernetes/
    └── main/
        └── apps/           # Application manifests, Helm values, and Kustomize overlays
```

## 🌐 Public Services

As part of my commitment to open-source communities, I offer the following public service:

- **DNS-over-HTTPS (DoH)**: `https://dns.nidr0x.win/dns-query`
  Powered by [TelltaleDNS](https://github.com/paimonsoror/telltaledns) and [Cloudflare](https://www.cloudflare.com). Configuration is available in [`values.yaml`](kubernetes/main/apps/telltaledns/values.yaml).

## 🏗️ Architecture

```mermaid
flowchart LR
    U["Users / Clients"] --> CF["Cloudflare (DNS, Tunnel, R2, Zero Trust)"]
    GH["GitHub Repository"] --> ARGO["Argo CD"]
    ARGO --> ROOT["App-of-apps<br/>argocd/argocd-apps.yaml"]
    ROOT --> CHILD["Child Applications<br/>argocd/apps/"]
    REN["Renovate + GitHub Actions"] --> GH
    CF --> CFLT["cloudflared"]

    subgraph INFRA["Homelab Infrastructure"]
      PVE["Proxmox Nodes"] --> TAL["Talos Kubernetes Cluster"]
    end

    CHILD --> TAL
    CFLT --> GW["Gateway API + Cilium"]

    subgraph PLATFORM["Core Platform Services"]
      GW
      CERT["cert-manager"]
      EXTDNS["external-dns"]
      EXTS["external-secrets"]
      NFS["CSI Driver NFS / NAS-backed app storage"]
      PXC["Proxmox CSI / local-lvm dynamic PVCs"]
      PG["CloudNativePG"]
      MON["VictoriaMetrics + VictoriaLogs + Grafana"]
    end

    TAL --> PLATFORM

    subgraph APPS["Workloads"]
      APP1["Feedloom / Home Assistant / n8n / TeslaMate / Transmission / Wallos"]
    end

    PLATFORM --> APPS
    APPS --> PG
    MON --> TAL
    PG --> R2["Cloudflare R2 (DB backups via Barman)"]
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

## 🛠️ Changelog

Check the [commit history](https://github.com/nidr0x/k8s-gitops/commits/master).

## 🗺️ Roadmap

- [ ] Move data-center workloads to VLAN 3 while keeping infrastructure management and Corosync on Trusted.
- [x] Establish the VictoriaMetrics, VictoriaLogs, and Grafana observability stack with dashboards and alerts.
- [ ] Expand observability coverage with service-specific dashboards and alerts.
- [x] Converge Argo CD application management on this repository's app-of-apps.
- [ ] Simplify the Argo CD bootstrap and sync/drift configuration.
- [x] Define and deploy baseline app-scoped NetworkPolicies.
- [ ] Extend NetworkPolicy coverage to remaining workloads and validate required traffic paths.
- [x] Create an architecture diagram.
