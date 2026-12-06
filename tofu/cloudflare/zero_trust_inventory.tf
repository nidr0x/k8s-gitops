// Zero Trust tunnel inventory relevant to nidr0x.win.

data "cloudflare_zero_trust_tunnel_cloudflared" "everest" {
  account_id = local.cloudflare_account_id
  tunnel_id  = "9a0ffdc6-2725-4fbc-bf4b-e137a7081be3"
}

data "cloudflare_zero_trust_tunnel_cloudflared" "proxmox_nidr0x_win" {
  account_id = local.cloudflare_account_id
  tunnel_id  = "222e0f84-63c6-4bd2-927e-aa8b33578914"
}

data "cloudflare_zero_trust_tunnel_cloudflared_routes" "all" {
  account_id = local.cloudflare_account_id
}
