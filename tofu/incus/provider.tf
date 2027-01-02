# Credentials are inherited from your local Incus client config (~/.config/incus/).
# No certificates, keys, or tokens should be committed to this repository.
provider "incus" {
  default_remote            = "k2"
  accept_remote_certificate = true

  remote {
    name    = "k2"
    address = "https://192.168.5.88:8443"
  }

  remote {
    name    = "everest"
    address = "https://192.168.5.11:8443"
  }
}
