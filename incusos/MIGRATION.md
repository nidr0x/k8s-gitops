# Migración de Proxmox VE a IncusOS (`k2` → `everest`)

Plan operativo para migrar los dos nodos **HP Elite Mini 600 G9** (`k2` y `everest`) a **IncusOS** con la mínima intervención manual y sin perder quorum en `etcd`.

## Resumen de responsabilidades

| Qué | Quién |
| --- | --- |
| StorageClass `local-path`, migración de PVCs, backup/restore de `opensre` y `local-ai`, drain/rejoin de nodos Talos, `tofu apply` | Agente / automatización |
| Activar **TPM 2.0 + Secure Boot** en BIOS y montar ISO/seed vía **JetKVM Virtual Media** (1 vez por nodo) | Usuario (remoto vía JetKVM) |

## Artefactos preparados

- Seeds de instalación desatendida: [seeds/k2/](seeds/k2/), [seeds/everest/](seeds/everest/) y plantilla [seeds/incus.yaml.example](seeds/incus.yaml.example) (copiar a `incus.yaml` con el certificado local sin commitear).
- OpenTofu para Incus: [tofu/incus/](../tofu/incus/) (mantiene las MACs actuales de todas las VMs Talos, `opensre` y `local-ai`).
- Provisioner de almacenamiento local para Talos: [local-path-provisioner.yaml](../argocd/apps/local-path-provisioner.yaml).

> **Prerrequisito Talos**: añadir un `UserVolumeConfig` llamado `local-path-provisioner` montado en `/var/mnt/local-path-provisioner` en los workers antes de mover los PVCs de `cloudnative-pg` y `kube-monitoring`.
>
> **Nota de red**: verificar el nombre real de la interfaz física (`enp2s0` vs `nic0`) si el `network.yaml` de IncusOS revierte tras el `confirmation_timeout: 5m`.

---

## Fase 1 — Preparar almacenamiento y backups (sin corte)

1. Desplegar `local-path-provisioner` vía Argo CD (`argocd/apps/local-path-provisioner.yaml`).
2. Migrar los **10 PVCs en `proxmox-k2-zfs`** (`k2`):
   - **A `nfs`**: `esphome/esphome-config`, `n8n/n8n-main-persistence`, `network-optimizer/network-optimizer-data`, `wallos/wallos-data`.
   - **A `local-path`**: los 6 PVCs de `kube-monitoring` (`vmagent` ×2, `victorialogs`, `vmalertmanager` ×2, `vmsingle`).
3. Hacer backup de la LXC **`local-ai` (VMID 108)** en `k2` hacia almacenamiento externo/NFS (12 vCPU, 24 GiB RAM, 80 GiB, iGPU `/dev/dri/*`).

## Fase 2 — Instalar IncusOS en `k2`

1. En `k2`, verificar que `controlplane-01` y `controlplane-02` siguen sanos en `everest` (2/3 = **quorum** de `etcd`).
2. Hacer `kubectl drain` y retirar `worker-02` y `controlplane-03` del clúster.
3. Preparar la ISO `SEED_DATA` (con `hdiutil` o `mkisofs`) para montar en **JetKVM Virtual Media** junto con la ISO de IncusOS:
   - `incusos/seeds/k2/install.yaml`
   - `incusos/seeds/k2/network.yaml`
   - `incusos/seeds/k2/incus.yaml` (copia local de `incus.yaml.example` con `~/.config/incus/client.crt`).
   ```bash
   hdiutil makehybrid -iso -joliet -default-volume-name SEED_DATA -o seed-k2.iso incusos/seeds/k2/
   ```
4. **[Intervención vía JetKVM — `k2`]**:
   - Subir la ISO de IncusOS y `seed-k2.iso` en **JetKVM Virtual Media**.
   - Entrar remotamente en BIOS HP → *Security → TPM Embedded Security*: hacer visible y activar **TPM 2.0**.
   - Activar **UEFI Secure Boot**.
   - Arrancar desde la ISO virtual de IncusOS en JetKVM y dejar que complete la instalación desatendida.

## Fase 3 — Recrear instancias en `k2` con OpenTofu

1. Comprobar conectividad con `https://192.168.5.88:8443` y registrar el remoto `k2` en `~/.config/incus`.
2. Cargar la imagen de Talos (`var.talos_image`) en el pool `local` de `k2`.
3. Ejecutar `tofu -chdir=tofu/incus apply` dirigido a `controlplane-03`, `worker-02` y `local-ai`.
4. Unir `controlplane-03` y `worker-02` al clúster Talos y esperar estado `Ready` y `etcd` sincronizado.
5. Restaurar los datos/servicios de `local-ai` dentro del contenedor Incus (verificar acceso a `/dev/dri/renderD128`).

## Fase 4 — Migrar `everest` y retirar Proxmox CSI

1. Migrar los **3 PVCs en `proxmox-k8s-local`** (`everest`):
   - **A `nfs`**: `homeassistant/predbat-config-pvc`.
   - **A `local-path`**: `cloudnative-pg/main-database-1` y `cloudnative-pg/main-database-2`.
2. Hacer backup de la VM **`opensre` (VMID 107)** en `everest`.
3. **Proteger quorum antes de drenar `everest`**: `everest` aloja `controlplane-01` y `controlplane-02` (2/3 del quorum). Antes de apagar `everest`, levantar temporalmente `controlplane-02` en `k2` (o comprobar que al menos 2 miembros de `etcd` estén vivos en `k2`) para que `etcd` **no pierda quorum**.
4. Hacer `kubectl drain` de los nodos en `everest`.
5. **[Intervención vía JetKVM — `everest`]**:
   - Generar `seed-everest.iso` (`SEED_DATA`) desde `incusos/seeds/everest/` y subirla junto con la ISO de IncusOS a **JetKVM Virtual Media**.
   - Entrar remotamente en BIOS HP → hacer visible y activar **TPM 2.0** (Secure Boot ya está activo).
   - Arrancar desde la ISO virtual de IncusOS en JetKVM y dejar que complete la instalación desatendida.
6. Ejecutar `tofu -chdir=tofu/incus apply` para levantar `controlplane-01`, `controlplane-02` (devolviéndolo a `everest` si se movió temporalmente), `worker-01` y `opensre`.
7. Unir nodos Talos, verificar cargas y backups, y restaurar `opensre`.
8. Eliminar `argocd/apps/proxmox-csi-plugin.yaml` y archivar `tofu/proxmox/`.
