terraform {
  backend "s3" {
    bucket                      = "nidr0x-homelab"
    key                         = "cloudflare/tofu.tfstate"
    region                      = "auto"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true

    endpoints = {
      s3 = "https://de6356c843cfe00a0c3ff3b669892ca9.r2.cloudflarestorage.com"
    }

    encrypt = true
  }
}
