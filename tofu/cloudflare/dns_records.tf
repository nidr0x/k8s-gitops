resource "cloudflare_dns_record" "cname_1c03d274" {
  zone_id = local.nidr0x_win_zone_id
  name    = "ip.nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "9a0ffdc6-2725-4fbc-bf4b-e137a7081be3.cfargotunnel.com"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "cname_9b3c915c" {
  zone_id = local.nidr0x_win_zone_id
  name    = "nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "nidr0x-win.pages.dev"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "cname_7db858e5" {
  zone_id = local.nidr0x_win_zone_id
  name    = "uptime.nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "uptimeflare-ckj.pages.dev"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "cname_93d973fd" {
  zone_id = local.nidr0x_win_zone_id
  name    = "*.nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "ip.nidr0x.win"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "cname_04d38f9d" {
  zone_id = local.nidr0x_win_zone_id
  name    = "radian.nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "radian-cku.pages.dev"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "txt_9705d105" {
  zone_id = local.nidr0x_win_zone_id
  name    = "_dmarc.nidr0x.win"
  type    = "TXT"
  ttl     = 1
  content = "\"v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s; rua=mailto:nidr0x@gmail.com\""
}

resource "cloudflare_dns_record" "txt_bd17098c" {
  zone_id = local.nidr0x_win_zone_id
  name    = "nidr0x.win"
  type    = "TXT"
  ttl     = 1
  content = "\"v=spf1 -all\""
}

resource "cloudflare_dns_record" "crodri_com_ip" {
  zone_id = local.crodri_com_zone_id
  name    = "ip.crodri.com"
  type    = "CNAME"
  ttl     = 1
  content = "9a0ffdc6-2725-4fbc-bf4b-e137a7081be3.cfargotunnel.com"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "crodri_com_wildcard" {
  zone_id = local.crodri_com_zone_id
  name    = "*.crodri.com"
  type    = "CNAME"
  ttl     = 1
  content = "ip.crodri.com"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "crodri_com_ip_non_proxied" {
  zone_id = local.crodri_com_zone_id
  name    = "ip-non-proxied.crodri.com"
  type    = "CNAME"
  ttl     = 1
  content = "he108x44egn.sn.mynetname.net"
  proxied = false
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "crodri_com_uptime" {
  zone_id = local.crodri_com_zone_id
  name    = "uptime.crodri.com"
  type    = "CNAME"
  ttl     = 1
  content = "uptimeflare-ckj.pages.dev"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "crodri_com_radian" {
  zone_id = local.crodri_com_zone_id
  name    = "radian.crodri.com"
  type    = "CNAME"
  ttl     = 1
  content = "radian-cku.pages.dev"
  proxied = true
  settings = {
    flatten_cname = false
  }
}
