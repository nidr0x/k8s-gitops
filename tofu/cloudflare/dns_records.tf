resource "cloudflare_dns_record" "cname_16b1b1d8" {
  zone_id = local.nidr0x_win_zone_id
  name    = "dietpi.nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "15c33171-725b-4973-a20d-8db1b0cddbf6.cfargotunnel.com"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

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

resource "cloudflare_dns_record" "cname_30070871" {
  zone_id = local.nidr0x_win_zone_id
  name    = "ip-non-proxied.nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "he108x44egn.sn.mynetname.net"
  proxied = false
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

resource "cloudflare_dns_record" "cname_19d2cae5" {
  zone_id = local.nidr0x_win_zone_id
  name    = "proxmox.nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "edd6324b-fc57-4d3f-aeb5-2f212685f2a0.cfargotunnel.com"
  proxied = true
  settings = {
    flatten_cname = false
  }
}

resource "cloudflare_dns_record" "cname_4fd73696" {
  zone_id = local.nidr0x_win_zone_id
  name    = "truenas.nidr0x.win"
  type    = "CNAME"
  ttl     = 1
  content = "edd6324b-fc57-4d3f-aeb5-2f212685f2a0.cfargotunnel.com"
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

resource "cloudflare_dns_record" "mx_58039272" {
  zone_id  = local.nidr0x_win_zone_id
  name     = "nidr0x.win"
  type     = "MX"
  ttl      = 1
  content  = "route3.mx.cloudflare.net"
  priority = 22
}

resource "cloudflare_dns_record" "mx_93102164" {
  zone_id  = local.nidr0x_win_zone_id
  name     = "nidr0x.win"
  type     = "MX"
  ttl      = 1
  content  = "route2.mx.cloudflare.net"
  priority = 98
}

resource "cloudflare_dns_record" "mx_40658705" {
  zone_id  = local.nidr0x_win_zone_id
  name     = "nidr0x.win"
  type     = "MX"
  ttl      = 1
  content  = "route1.mx.cloudflare.net"
  priority = 60
}

resource "cloudflare_dns_record" "txt_6f450e35" {
  zone_id = local.nidr0x_win_zone_id
  name    = "_acme-challenge.nidr0x.win"
  type    = "TXT"
  ttl     = 120
  content = "JklLi8PKx60zpUq1p9xJoXndwai8u39FJoODCysF6Lo"
}

resource "cloudflare_dns_record" "txt_2fc63769" {
  zone_id = local.nidr0x_win_zone_id
  name    = "cf2024-1._domainkey.nidr0x.win"
  type    = "TXT"
  ttl     = 1
  content = "\"v=DKIM1; h=sha256; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAiweykoi+o48IOGuP7GR3X0MOExCUDY/BCRHoWBnh3rChl7WhdyCxW3jgq1daEjPPqoi7sJvdg5hEQVsgVRQP4DcnQDVjGMbASQtrY4WmB1VebF+RPJB2ECPsEDTpeiI5ZyUAwJaVX7r6bznU67g7LvFq35yIo4sdlmtZGV+i0H4cpYH9+3JJ78k\" \"m4KXwaf9xUJCWF6nxeD+qG6Fyruw1Qlbds2r85U9dkNDVAS3gioCvELryh1TxKGiVTkg4wqHTyHfWsp7KD3WQHYJn0RyfJJu6YEmL77zonn7p2SRMvTMP3ZEXibnC9gz3nnhR6wcYL8Q7zXypKTMD58bTixDSJwIDAQAB\""
}

resource "cloudflare_dns_record" "txt_9705d105" {
  zone_id = local.nidr0x_win_zone_id
  name    = "_dmarc.nidr0x.win"
  type    = "TXT"
  ttl     = 1
  content = "\"v=DMARC1; p=none; rua=mailto:nidr0x@gmail.com\""
}

resource "cloudflare_dns_record" "txt_2529a29a" {
  zone_id = local.nidr0x_win_zone_id
  name    = "_dmarc.nidr0x.win"
  type    = "TXT"
  ttl     = 1
  content = "\"v=DMARC1; p=none; rua=mailto:b4052c6ba6694f66a8f322ef05788b5e@dmarc-reports.cloudflare.net\""
}

resource "cloudflare_dns_record" "txt_bd17098c" {
  zone_id = local.nidr0x_win_zone_id
  name    = "nidr0x.win"
  type    = "TXT"
  ttl     = 1
  content = "\"v=spf1 include:_spf.mx.cloudflare.net ~all\""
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
