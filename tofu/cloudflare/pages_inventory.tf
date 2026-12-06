// Cloudflare-managed Pages assets relevant to nidr0x.win.

data "cloudflare_pages_project" "nidr0x_win" {
  account_id   = local.cloudflare_account_id
  project_name = "nidr0x-win"
}

data "cloudflare_pages_domain" "nidr0x_win_apex" {
  account_id   = local.cloudflare_account_id
  project_name = data.cloudflare_pages_project.nidr0x_win.name
  domain_name  = local.nidr0x_win_zone_name
}

data "cloudflare_pages_project" "uptimeflare" {
  account_id   = local.cloudflare_account_id
  project_name = "uptimeflare"
}

data "cloudflare_pages_domain" "uptime_nidr0x_win" {
  account_id   = local.cloudflare_account_id
  project_name = data.cloudflare_pages_project.uptimeflare.name
  domain_name  = "uptime.nidr0x.win"
}

data "cloudflare_pages_project" "radian" {
  account_id   = local.cloudflare_account_id
  project_name = "radian"
}

data "cloudflare_pages_domain" "radian_nidr0x_win" {
  account_id   = local.cloudflare_account_id
  project_name = data.cloudflare_pages_project.radian.name
  domain_name  = "radian.nidr0x.win"
}
