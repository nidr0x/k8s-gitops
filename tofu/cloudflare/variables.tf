variable "cloudflare_api_token" {
  description = "Cloudflare API token used by OpenTofu."
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
}
