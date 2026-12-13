resource "proxmox_node_config" "everest" {
  node_name = "everest"

  lifecycle {
    prevent_destroy = true
  }
}

resource "proxmox_node_config" "k2" {
  node_name = "k2"

  lifecycle {
    prevent_destroy = true
  }
}

resource "proxmox_cluster_options" "cluster" {
  keyboard   = "es"
  mac_prefix = "BC:24:11"

  lifecycle {
    prevent_destroy = true
  }
}
