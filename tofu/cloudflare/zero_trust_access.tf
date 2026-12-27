// Cloudflare Zero Trust Access application for Ember P2P.

resource "cloudflare_zero_trust_access_application" "emberd" {
  account_id                = local.cloudflare_account_id
  name                      = "Ember P2P"
  domain                    = "emberd.nidr0x.win"
  type                      = "self_hosted"
  session_duration          = "24h"
  allowed_idps              = ["961d12f7-4d01-45db-a6e7-754bcf5d41cc"]
  auto_redirect_to_identity = true
}
