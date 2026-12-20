output "pages_domains" {
  description = "Cloudflare Pages custom domains tracked for nidr0x.win."
  value = {
    apex   = data.cloudflare_pages_domain.nidr0x_win_apex.domain_name
    uptime = data.cloudflare_pages_domain.uptime_nidr0x_win.domain_name
    radian = data.cloudflare_pages_domain.radian_nidr0x_win.domain_name
  }
}

output "tunnels" {
  description = "Cloudflare Zero Trust tunnel IDs tracked in this module."
  value = {
    everest            = data.cloudflare_zero_trust_tunnel_cloudflared.everest.id
    proxmox_nidr0x_win = data.cloudflare_zero_trust_tunnel_cloudflared.proxmox_nidr0x_win.id
  }
}

output "tunnel_routes" {
  description = "Cloudflare Zero Trust tunnel routes inventory."
  value       = data.cloudflare_zero_trust_tunnel_cloudflared_routes.all.result
}

output "crodri_pages_domains" {
  description = "Cloudflare Pages custom domains tracked for crodri.com."
  value = {
    apex   = data.cloudflare_pages_domain.crodri_com_apex.domain_name
    uptime = cloudflare_pages_domain.uptime_crodri_com.name
    radian = cloudflare_pages_domain.radian_crodri_com.name
  }
}
