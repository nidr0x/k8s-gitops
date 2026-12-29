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

  allowed_idps = ["961d12f7-4d01-45db-a6e7-754bcf5d41cc"]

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

  allowed_idps = ["961d12f7-4d01-45db-a6e7-754bcf5d41cc"]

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

resource "cloudflare_zero_trust_access_application" "predbat" {
  account_id                = local.cloudflare_account_id
  name                      = "Predbat"
  domain                    = "predbat.crodri.com"
  type                      = "self_hosted"
  session_duration          = "24h"
  auto_redirect_to_identity = true

  allowed_idps = ["961d12f7-4d01-45db-a6e7-754bcf5d41cc"]

  policies = [{
    id         = cloudflare_zero_trust_access_policy.allow_owner.id
    precedence = 1
  }]
}
