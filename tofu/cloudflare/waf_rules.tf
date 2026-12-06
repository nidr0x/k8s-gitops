resource "cloudflare_ruleset" "nidr0x_win_firewall_custom" {
  zone_id     = local.nidr0x_win_zone_id
  name        = "default"
  description = ""
  kind        = "zone"
  phase       = "http_request_firewall_custom"

  rules = [
    {
      ref         = "d403ed9cc0bb499596201d2633ac09d1"
      description = "Keep Pocket ID first-admin creation on the internal gateway"
      enabled     = true
      expression  = "http.host eq \"id.nidr0x.win\" and http.request.method eq \"POST\" and http.request.uri.path eq \"/api/signup/setup\""
      action      = "block"
    },
  ]
}
