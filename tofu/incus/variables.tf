variable "storage_pool" {
  description = "Incus storage pool used for VM and container root disks."
  type        = string
  default     = "local"
}

variable "network_bridge" {
  description = "IncusOS host bridge connected to trunk interface."
  type        = string
  default     = "enp2s0"
}

variable "talos_image" {
  description = "Alias or remote reference for the Talos Linux VM image in Incus."
  type        = string
  default     = "talos-latest"
}

variable "opensre_image" {
  description = "Image used to bootstrap the opensre VM."
  type        = string
  default     = "images:debian/13"
}

variable "local_ai_image" {
  description = "Image used to bootstrap the local-ai Ubuntu container."
  type        = string
  default     = "images:ubuntu/24.04"
}
