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
    {
      ref         = "block_common_probing_paths"
      description = "Block common vulnerability and secret probing paths"
      enabled     = true
      expression  = "(starts_with(lower(http.request.uri.path), \"/.env\") or starts_with(lower(http.request.uri.path), \"/.git\") or starts_with(lower(http.request.uri.path), \"/.svn\") or starts_with(lower(http.request.uri.path), \"/.hg\") or starts_with(lower(http.request.uri.path), \"/.aws\") or starts_with(lower(http.request.uri.path), \"/.ssh\") or lower(http.request.uri.path) eq \"/.ds_store\" or starts_with(lower(http.request.uri.path), \"/wp-login.php\") or starts_with(lower(http.request.uri.path), \"/wp-admin\") or starts_with(lower(http.request.uri.path), \"/wp-includes\") or starts_with(lower(http.request.uri.path), \"/wp-content\") or lower(http.request.uri.path) eq \"/xmlrpc.php\" or starts_with(lower(http.request.uri.path), \"/phpmyadmin\") or starts_with(lower(http.request.uri.path), \"/pma\") or starts_with(lower(http.request.uri.path), \"/adminer\") or starts_with(lower(http.request.uri.path), \"/cgi-bin\") or starts_with(lower(http.request.uri.path), \"/boaform\") or starts_with(lower(http.request.uri.path), \"/actuator\") or starts_with(lower(http.request.uri.path), \"/vendor/phpunit\"))"
      action      = "block"
    },
    {
      ref         = "block_exposed_metrics_and_registration"
      description = "Block exposed internal metrics and registration endpoints"
      enabled     = true
      expression  = "(lower(http.request.uri.path) eq \"/metrics\" or starts_with(lower(http.request.uri.path), \"/metrics/\") or (http.host eq \"monitoring.nidr0x.win\" and starts_with(lower(http.request.uri.path), \"/grafana/metrics\")) or (http.host eq \"n8n.nidr0x.win\" and starts_with(lower(http.request.uri.path), \"/rest/owner/setup\")) or (http.host eq \"wallos.nidr0x.win\" and lower(http.request.uri.path) eq \"/registration.php\"))"
      action      = "block"
    },
    {
      ref         = "block_high_risk_countries"
      description = "Block high-risk countries on private homelab hosts"
      enabled     = true
      expression  = "(ip.geoip.country in {\"AF\" \"BD\" \"BR\" \"BY\" \"CN\" \"ID\" \"IN\" \"IR\" \"KP\" \"NG\" \"OM\" \"PK\" \"RU\" \"SY\" \"VN\"} and not http.host in {\"nidr0x.win\" \"uptime.nidr0x.win\" \"radian.nidr0x.win\"})"
      action      = "block"
    },
  ]
}

resource "cloudflare_ruleset" "nidr0x_win_ratelimit" {
  zone_id     = local.nidr0x_win_zone_id
  name        = "default"
  description = ""
  kind        = "zone"
  phase       = "http_ratelimit"

  rules = [
    {
      ref         = "ratelimit_login_post_endpoints"
      description = "Rate limit POST login and authentication endpoints by IP"
      enabled     = true
      expression  = "http.request.method eq \"POST\" and ((http.host eq \"ha.nidr0x.win\" and starts_with(lower(http.request.uri.path), \"/auth/\")) or (http.host eq \"id.nidr0x.win\" and (starts_with(lower(http.request.uri.path), \"/api/webauthn/\") or starts_with(lower(http.request.uri.path), \"/api/one-time-access-token\"))) or (http.host eq \"n8n.nidr0x.win\" and starts_with(lower(http.request.uri.path), \"/rest/login\")) or (http.host eq \"wallos.nidr0x.win\" and lower(http.request.uri.path) in {\"/login.php\" \"/passwordreset.php\"}) or lower(http.request.uri.path) in {\"/login\" \"/api/login\" \"/auth/login\"})"
      action      = "block"
      ratelimit = {
        characteristics     = ["cf.colo.id", "ip.src"]
        period              = 10
        requests_per_period = 10
        mitigation_timeout  = 10
      }
    },
  ]
}

resource "cloudflare_ruleset" "crodri_com_firewall_custom" {
  zone_id     = local.crodri_com_zone_id
  name        = "default"
  description = ""
  kind        = "zone"
  phase       = "http_request_firewall_custom"

  rules = [
    {
      ref         = "block_common_probing_paths"
      description = "Block common vulnerability and secret probing paths"
      enabled     = true
      expression  = "(starts_with(lower(http.request.uri.path), \"/.env\") or starts_with(lower(http.request.uri.path), \"/.git\") or starts_with(lower(http.request.uri.path), \"/.svn\") or starts_with(lower(http.request.uri.path), \"/.hg\") or starts_with(lower(http.request.uri.path), \"/.aws\") or starts_with(lower(http.request.uri.path), \"/.ssh\") or lower(http.request.uri.path) eq \"/.ds_store\" or starts_with(lower(http.request.uri.path), \"/wp-login.php\") or starts_with(lower(http.request.uri.path), \"/wp-admin\") or starts_with(lower(http.request.uri.path), \"/wp-includes\") or starts_with(lower(http.request.uri.path), \"/wp-content\") or lower(http.request.uri.path) eq \"/xmlrpc.php\" or starts_with(lower(http.request.uri.path), \"/phpmyadmin\") or starts_with(lower(http.request.uri.path), \"/pma\") or starts_with(lower(http.request.uri.path), \"/adminer\") or starts_with(lower(http.request.uri.path), \"/cgi-bin\") or starts_with(lower(http.request.uri.path), \"/boaform\") or starts_with(lower(http.request.uri.path), \"/actuator\") or starts_with(lower(http.request.uri.path), \"/vendor/phpunit\"))"
      action      = "block"
    },
    {
      ref         = "block_exposed_metrics_and_registration"
      description = "Block exposed internal metrics, setup, and registration endpoints"
      enabled     = true
      expression  = "(lower(http.request.uri.path) eq \"/metrics\" or starts_with(lower(http.request.uri.path), \"/metrics/\") or (http.host eq \"id.crodri.com\" and http.request.method in {\"GET\" \"POST\"} and http.request.uri.path eq \"/api/signup/setup\") or (http.host eq \"monitoring.crodri.com\" and starts_with(lower(http.request.uri.path), \"/grafana/metrics\")) or (http.host eq \"n8n.crodri.com\" and starts_with(lower(http.request.uri.path), \"/rest/owner/setup\")) or (http.host eq \"wallos.crodri.com\" and lower(http.request.uri.path) eq \"/registration.php\"))"
      action      = "block"
    },
    {
      ref         = "block_pocket_id_admin_and_sensitive_apis"
      description = "Keep Pocket ID admin UI and sensitive management APIs internal"
      enabled     = true
      expression  = "http.host eq \"id.crodri.com\" and (lower(http.request.uri.path) eq \"/settings\" or starts_with(lower(http.request.uri.path), \"/settings/\") or lower(http.request.uri.path) eq \"/api/users\" or starts_with(lower(http.request.uri.path), \"/api/users/\") or lower(http.request.uri.path) eq \"/api/user-groups\" or starts_with(lower(http.request.uri.path), \"/api/user-groups/\") or lower(http.request.uri.path) eq \"/api/api-keys\" or starts_with(lower(http.request.uri.path), \"/api/api-keys/\") or lower(http.request.uri.path) eq \"/api/audit-logs\" or starts_with(lower(http.request.uri.path), \"/api/audit-logs/\") or (lower(http.request.uri.path) eq \"/api/application-configuration\" and http.request.method ne \"GET\") or lower(http.request.uri.path) eq \"/api/application-configuration/all\" or starts_with(lower(http.request.uri.path), \"/api/application-configuration/all/\") or (starts_with(lower(http.request.uri.path), \"/api/application-configuration/\") and http.request.method ne \"GET\") or lower(http.request.uri.path) eq \"/api/custom-claims\" or starts_with(lower(http.request.uri.path), \"/api/custom-claims/\") or starts_with(lower(http.request.uri.path), \"/api/one-time-access-token\") or starts_with(lower(http.request.uri.path), \"/api/oidc/clients\"))"
      action      = "block"
    },
    {
      ref         = "challenge_pocket_id_suspicious_auth"
      description = "Managed challenge on Pocket ID interactive auth for suspicious traffic"
      enabled     = true
      expression  = "http.host eq \"id.crodri.com\" and (lower(http.request.uri.path) eq \"/login\" or starts_with(lower(http.request.uri.path), \"/login/\") or lower(http.request.uri.path) eq \"/authorize\" or starts_with(lower(http.request.uri.path), \"/api/webauthn/\")) and (cf.threat_score > 10 or http.user_agent eq \"\")"
      action      = "managed_challenge"
    },
    {
      ref         = "block_high_risk_countries"
      description = "Block high-risk countries on private homelab hosts"
      enabled     = true
      expression  = "(ip.geoip.country in {\"AF\" \"BD\" \"BR\" \"BY\" \"CN\" \"ID\" \"IN\" \"IR\" \"KP\" \"NG\" \"OM\" \"PK\" \"RU\" \"SY\" \"VN\"} and not http.host in {\"crodri.com\" \"uptime.crodri.com\" \"radian.crodri.com\"})"
      action      = "block"
    },
  ]
}

resource "cloudflare_ruleset" "crodri_com_ratelimit" {
  zone_id     = local.crodri_com_zone_id
  name        = "default"
  description = ""
  kind        = "zone"
  phase       = "http_ratelimit"

  rules = [
    {
      ref         = "ratelimit_login_post_endpoints"
      description = "Rate limit login and authentication endpoints by IP"
      enabled     = true
      expression  = "((http.host eq \"id.crodri.com\" and ((http.request.method in {\"GET\" \"POST\"} and starts_with(lower(http.request.uri.path), \"/api/webauthn/\")) or (http.request.method eq \"POST\" and (lower(http.request.uri.path) eq \"/api/oidc/token\" or starts_with(lower(http.request.uri.path), \"/api/one-time-access-token\"))))) or (http.request.method eq \"POST\" and ((http.host eq \"ha.crodri.com\" and starts_with(lower(http.request.uri.path), \"/auth/\")) or (http.host eq \"n8n.crodri.com\" and starts_with(lower(http.request.uri.path), \"/rest/login\")) or (http.host eq \"wallos.crodri.com\" and lower(http.request.uri.path) in {\"/login.php\" \"/passwordreset.php\"}) or lower(http.request.uri.path) in {\"/login\" \"/api/login\" \"/auth/login\"})))"
      action      = "block"
      ratelimit = {
        characteristics     = ["cf.colo.id", "ip.src"]
        period              = 10
        requests_per_period = 5
        mitigation_timeout  = 10
      }
    },
  ]
}
