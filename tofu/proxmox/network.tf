resource "proxmox_network_linux_bridge" "vmbr0" {
  node_name = "everest"
  name      = "vmbr0"

  address    = "192.168.1.11/24"
  gateway    = "192.168.1.1"
  autostart  = true
  vlan_aware = true
  ports      = ["nic0"]

  lifecycle {
    prevent_destroy = true
  }
}

resource "proxmox_network_linux_bridge" "k2_vmbr0" {
  node_name = "k2"
  name      = "vmbr0"

  address    = "192.168.1.88/24"
  gateway    = "192.168.1.1"
  autostart  = true
  vlan_aware = true
  ports      = ["nic0"]

  lifecycle {
    prevent_destroy = true
  }
}
