resource "cloudflare_ruleset" "nidr0x_win_redirect" {
  zone_id     = local.nidr0x_win_zone_id
  name        = "default"
  description = ""
  kind        = "zone"
  phase       = "http_request_dynamic_redirect"

  rules = [
    {
      ref         = "e2c87750f9ad4b0ba52499e3257b2d4f"
      description = "Redirect from WWW to Root [Template]"
      enabled     = true
      expression  = "(http.request.full_uri wildcard r\"https://www.*\")"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = true
          target_url = {
            expression = "wildcard_replace(http.request.full_uri, r\"https://www.*\", r\"https://$${1}\")"
          }
        }
      }
    },
    {
      ref         = "redirect_apex_to_crodri"
      description = "Redirect nidr0x.win apex to crodri.com"
      enabled     = true
      expression  = "http.host eq \"nidr0x.win\""
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = true
          target_url = {
            expression = "concat(\"https://crodri.com\", http.request.uri.path)"
          }
        }
      }
    },
    {
      ref         = "redirect_uptime_to_crodri"
      description = "Redirect uptime.nidr0x.win to uptime.crodri.com"
      enabled     = true
      expression  = "http.host eq \"uptime.nidr0x.win\""
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = true
          target_url = {
            expression = "concat(\"https://uptime.crodri.com\", http.request.uri.path)"
          }
        }
      }
    },
    {
      ref         = "redirect_radian_to_crodri"
      description = "Redirect radian.nidr0x.win to radian.crodri.com"
      enabled     = true
      expression  = "http.host eq \"radian.nidr0x.win\""
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = true
          target_url = {
            expression = "concat(\"https://radian.crodri.com\", http.request.uri.path)"
          }
        }
      }
    },
  ]
}
