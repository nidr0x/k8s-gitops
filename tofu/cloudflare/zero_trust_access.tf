// Cloudflare Zero Trust Access application for Ember P2P.

resource "cloudflare_zero_trust_access_application" "emberd" {
  account_id                = local.cloudflare_account_id
  name                      = "Ember P2P"
  domain                    = "emberd.crodri.com"
  type                      = "self_hosted"
  session_duration          = "24h"
  allowed_idps              = ["961d12f7-4d01-45db-a6e7-754bcf5d41cc"]
  auto_redirect_to_identity = true
}

resource "cloudflare_zero_trust_access_identity_provider" "pocket_id" {
  account_id = local.cloudflare_account_id
  name       = "Pocket ID"
  type       = "oidc"

  config = {
    client_id     = var.pocket_id_access_client_id
    client_secret = var.pocket_id_access_client_secret
    auth_url      = "https://id.crodri.com/authorize"
    token_url     = "https://id.crodri.com/api/oidc/token"
    certs_url     = "https://id.crodri.com/.well-known/jwks.json"
    pkce_enabled  = true
    scopes        = ["openid", "email", "profile"]
  }
}

resource "cloudflare_zero_trust_access_policy" "allow_owner" {
  account_id = local.cloudflare_account_id
  name       = "Allow owner via Pocket ID"
  decision   = "allow"

  include = [
    for email in var.cloudflare_access_allowed_emails : {
      email = {
        email = email
      }
    }
  ]
}

resource "cloudflare_zero_trust_access_policy" "bypass_webhooks" {
  account_id = local.cloudflare_account_id
  name       = "Bypass auth for webhooks"
  decision   = "bypass"

  include = [{
    everyone = {}
  }]
}

resource "cloudflare_zero_trust_access_application" "transmission" {
  account_id                = local.cloudflare_account_id
  name                      = "Transmission"
  domain                    = "transmission.crodri.com"
  type                      = "self_hosted"
  session_duration          = "24h"
  auto_redirect_to_identity = true

  allowed_idps = [
    cloudflare_zero_trust_access_identity_provider.pocket_id.id
  ]

  policies = [{
    id         = cloudflare_zero_trust_access_policy.allow_owner.id
    precedence = 1
  }]
}

resource "cloudflare_zero_trust_access_application" "n8n" {
  account_id                = local.cloudflare_account_id
  name                      = "n8n"
  domain                    = "n8n.crodri.com"
  type                      = "self_hosted"
  session_duration          = "24h"
  auto_redirect_to_identity = true

  allowed_idps = [
    cloudflare_zero_trust_access_identity_provider.pocket_id.id
  ]

  policies = [{
    id         = cloudflare_zero_trust_access_policy.allow_owner.id
    precedence = 1
  }]
}

resource "cloudflare_zero_trust_access_application" "n8n_webhooks" {
  account_id = local.cloudflare_account_id
  name       = "n8n Webhooks"
  domain     = "n8n.crodri.com/webhook"
  type       = "self_hosted"

  policies = [{
    id         = cloudflare_zero_trust_access_policy.bypass_webhooks.id
    precedence = 1
  }]
}

resource "cloudflare_zero_trust_access_application" "n8n_webhooks_test" {
  account_id = local.cloudflare_account_id
  name       = "n8n Test Webhooks"
  domain     = "n8n.crodri.com/webhook-test"
  type       = "self_hosted"

  policies = [{
    id         = cloudflare_zero_trust_access_policy.bypass_webhooks.id
    precedence = 1
  }]
}
