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

resource "cloudflare_zone_setting" "crodri_com_ssl" {
  zone_id    = local.crodri_com_zone_id
  setting_id = "ssl"
  value      = "strict"
}

resource "cloudflare_zone_setting" "crodri_com_always_use_https" {
  zone_id    = local.crodri_com_zone_id
  setting_id = "always_use_https"
  value      = "on"
}

resource "cloudflare_zone_setting" "nidr0x_win_min_tls_version" {
  zone_id    = local.nidr0x_win_zone_id
  setting_id = "min_tls_version"
  value      = "1.2"
}

resource "cloudflare_zone_setting" "nidr0x_win_ssl" {
  zone_id    = local.nidr0x_win_zone_id
  setting_id = "ssl"
  value      = "strict"
}

resource "cloudflare_zone_setting" "nidr0x_win_always_use_https" {
  zone_id    = local.nidr0x_win_zone_id
  setting_id = "always_use_https"
  value      = "on"
}
