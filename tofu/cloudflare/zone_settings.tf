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
