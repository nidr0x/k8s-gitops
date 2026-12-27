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

resource "cloudflare_zone_setting" "crodri_com_challenge_ttl" {
  zone_id    = local.crodri_com_zone_id
  setting_id = "challenge_ttl"
  value      = 1800
}

resource "cloudflare_bot_management" "crodri_com" {
  zone_id    = local.crodri_com_zone_id
  fight_mode = true
}

resource "cloudflare_ruleset" "crodri_com_pocket_id_config" {
  zone_id     = local.crodri_com_zone_id
  name        = "Pocket ID hostname configuration"
  description = "Disable Rocket Loader for Pocket ID so WebAuthn and app scripts run unmodified."
  kind        = "zone"
  phase       = "http_config_settings"

  rules = [
    {
      ref         = "pocket_id_disable_rocket_loader"
      description = "Disable Rocket Loader for Pocket ID"
      enabled     = true
      expression  = "http.host eq \"id.crodri.com\""
      action      = "set_config"
      action_parameters = {
        rocket_loader = false
      }
    },
  ]
}

resource "cloudflare_ruleset" "crodri_com_pocket_id_cache" {
  zone_id     = local.crodri_com_zone_id
  name        = "default"
  description = "Bypass cache for Pocket ID"
  kind        = "zone"
  phase       = "http_request_cache_settings"

  rules = [
    {
      ref         = "pocket_id_bypass_cache"
      description = "Bypass Cloudflare cache for Pocket ID"
      enabled     = true
      expression  = "http.host eq \"id.crodri.com\""
      action      = "set_cache_settings"
      action_parameters = {
        cache = false
      }
    },
  ]
}

resource "cloudflare_ruleset" "crodri_com_pocket_id_headers" {
  zone_id     = local.crodri_com_zone_id
  name        = "default"
  description = "Security response headers for Pocket ID"
  kind        = "zone"
  phase       = "http_response_headers_transform"

  rules = [
    {
      ref         = "pocket_id_security_headers"
      description = "Set anti-clickjacking, referrer, and nosniff headers for Pocket ID"
      enabled     = true
      expression  = "http.host eq \"id.crodri.com\""
      action      = "rewrite"
      action_parameters = {
        headers = {
          "X-Frame-Options" = {
            operation = "set"
            value     = "DENY"
          }
          "Referrer-Policy" = {
            operation = "set"
            value     = "no-referrer"
          }
          "X-Content-Type-Options" = {
            operation = "set"
            value     = "nosniff"
          }
        }
      }
    },
  ]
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
