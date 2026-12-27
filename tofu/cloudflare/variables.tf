variable "cloudflare_api_token" {
  description = "Cloudflare API token used by OpenTofu."
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
}

variable "pocket_id_access_client_id" {
  description = "Pocket ID OIDC client ID used by Cloudflare Zero Trust Access."
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
}

variable "pocket_id_access_client_secret" {
  description = "Pocket ID OIDC client secret used by Cloudflare Zero Trust Access."
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
}

variable "cloudflare_access_allowed_emails" {
  description = "Email addresses allowed to access self-hosted apps via Cloudflare Access."
  type        = list(string)
  default     = ["nidr0x@gmail.com"]
}
