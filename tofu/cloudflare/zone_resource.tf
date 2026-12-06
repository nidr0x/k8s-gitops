resource "cloudflare_zone" "nidr0x_win" {
  account = {
    id = local.cloudflare_account_id
  }

  name = local.nidr0x_win_zone_name
  type = "full"
}
