resource "proxmox_virtual_environment_container" "local_ai" {
  node_name     = "k2"
  vm_id         = 108
  unprivileged  = true
  start_on_boot = true
  started       = true

  cpu {
    architecture = "amd64"
    cores        = 12
  }

  memory {
    dedicated = 24576
    swap      = 2048
  }

  disk {
    datastore_id = "local-zfs"
    size         = 80
  }

  features {
    nesting = true
  }

  initialization {
    hostname = "local-ai"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }

  network_interface {
    name        = "eth0"
    bridge      = "vmbr0"
    firewall    = false
    mac_address = "BC:24:11:AF:6C:C3"
  }

  device_passthrough {
    path = "/dev/dri/card1"
    mode = "0666"
  }

  device_passthrough {
    path = "/dev/dri/renderD128"
    mode = "0666"
  }

  operating_system {
    template_file_id = "local:vztmpl/ubuntu-24.04-standard_24.04-2_amd64.tar.zst"
    type             = "ubuntu"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      disk,
      operating_system,
    ]
  }
}
