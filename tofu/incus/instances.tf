locals {
  talos_vms = {
    controlplane-01 = {
      remote = "everest"
      cpu    = "2"
      memory = "8GiB"
      disk   = "20GiB"
      hwaddr = "BC:24:11:9C:06:43"
    }
    controlplane-02 = {
      remote = "everest"
      cpu    = "2"
      memory = "8GiB"
      disk   = "20GiB"
      hwaddr = "BC:24:11:75:DD:27"
    }
    worker-01 = {
      remote = "everest"
      cpu    = "4"
      memory = "16GiB"
      disk   = "40GiB"
      hwaddr = "BC:24:11:85:FB:FC"
    }
    controlplane-03 = {
      remote = "k2"
      cpu    = "2"
      memory = "8GiB"
      disk   = "20GiB"
      hwaddr = "BC:24:11:FA:05:75"
    }
    worker-02 = {
      remote = "k2"
      cpu    = "4"
      memory = "16GiB"
      disk   = "40GiB"
      hwaddr = "BC:24:11:CA:61:A3"
    }
  }
}

resource "incus_storage_volume" "worker_data" {
  for_each = {
    for k, v in local.talos_vms : k => v
    if startswith(k, "worker-")
  }

  name         = "${each.key}-data"
  remote       = each.value.remote
  pool         = var.storage_pool
  content_type = "block"

  config = {
    size = "120GiB"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "incus_instance" "talos" {
  for_each = local.talos_vms

  name   = each.key
  remote = each.value.remote
  image  = var.talos_image
  type   = "virtual-machine"

  config = {
    "boot.autostart"      = "true"
    "limits.cpu"          = each.value.cpu
    "limits.memory"       = each.value.memory
    "security.secureboot" = "false"
  }

  device {
    name = "root"
    type = "disk"
    properties = {
      path = "/"
      pool = var.storage_pool
      size = each.value.disk
    }
  }

  dynamic "device" {
    for_each = startswith(each.key, "worker-") ? [each.key] : []
    content {
      name = "data"
      type = "disk"
      properties = {
        pool   = var.storage_pool
        source = incus_storage_volume.worker_data[device.value].name
      }
    }
  }

  device {
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.network_bridge
      vlan    = "3"
      hwaddr  = each.value.hwaddr
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "incus_instance" "operations_center" {
  name    = "operations-center"
  remote  = "everest"
  project = "default"
  type    = "virtual-machine"

  config = {
    "boot.autostart"      = "true"
    "limits.cpu"          = "2"
    "limits.memory"       = "4GiB"
    "security.secureboot" = "false"
  }

  device {
    name = "root"
    type = "disk"
    properties = {
      path = "/"
      pool = var.storage_pool
      size = "50GiB"
    }
  }

  device {
    name = "vtpm"
    type = "tpm"
    properties = {
      path = "/dev/tpm0"
    }
  }

  device {
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.network_bridge
      vlan    = "3"
      hwaddr  = "BC:24:11:0C:00:01"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "incus_instance" "opensre" {
  name   = "opensre"
  remote = "everest"
  image  = var.opensre_image
  type   = "virtual-machine"

  config = {
    "boot.autostart" = "true"
    "limits.cpu"     = "1"
    "limits.memory"  = "2GiB"
  }

  device {
    name = "root"
    type = "disk"
    properties = {
      path = "/"
      pool = var.storage_pool
      size = "16GiB"
    }
  }

  device {
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.network_bridge
      vlan    = "3"
      hwaddr  = "BC:24:11:51:E7:E0"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "incus_instance" "local_ai" {
  name   = "local-ai"
  remote = "k2"
  image  = var.local_ai_image
  type   = "container"

  config = {
    "boot.autostart"   = "true"
    "limits.cpu"       = "12"
    "limits.memory"    = "24GiB"
    "security.nesting" = "true"
  }

  device {
    name = "root"
    type = "disk"
    properties = {
      path = "/"
      pool = var.storage_pool
      size = "80GiB"
    }
  }

  device {
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = var.network_bridge
      vlan    = "3"
      hwaddr  = "BC:24:11:AF:6C:C3"
    }
  }

  # Intel iGPU passthrough (replaces /dev/dri/card1 + /dev/dri/renderD128 from Proxmox LXC 108)
  device {
    name = "gpu"
    type = "gpu"
    properties = {
      gputype = "physical"
      mode    = "0666"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
