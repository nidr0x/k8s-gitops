resource "cloudflare_zone_setting" "crodri_com_min_tls_version" {
  zone_id    = local.crodri_com_zone_id
  setting_id = "min_tls_version"
  value      = "1.2"
}

resource "cloudflare_zone_setting" "crodri_com_browser_cache_ttl" {
  zone_id    = local.crodri_com_zone_id
  setting_id = "browser_cache_ttl"
  value      = 0
}

resource "cloudflare_zone_setting" "crodri_com_security_header" {
  zone_id    = local.crodri_com_zone_id
  setting_id = "security_header"
  value = {
    strict_transport_security = {
      enabled            = true
      max_age            = 15552000
      include_subdomains = true
      preload            = true
      nosniff            = true
    }
  }
}
