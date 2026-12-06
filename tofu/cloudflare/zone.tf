locals {
  cloudflare_account_id = "de6356c843cfe00a0c3ff3b669892ca9"
  nidr0x_win_zone_id    = "e9805115c69cf5984ca29eea02f7aadd"
  nidr0x_win_zone_name  = "nidr0x.win"
}

data "cloudflare_zone" "nidr0x_win" {
  zone_id = local.nidr0x_win_zone_id
}
