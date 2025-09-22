# Tell terraform to use the provider and select a version.
terraform {
  required_version = ">=1.9.8"
  backend "http" {}
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
    hetznerdns = {
      source = "timohirt/hetznerdns"
      version = "2.1.0"
    }
    # hetzner = {
    #   source = "opsheaven/hetzner"
    #   version = "0.2.0"
    # }
  }
}

# provider "hetzner" {
#   dns_api_enabled = true
# }

data "hetznerdns_zone" "chasacademy-dev" {
  name = "chasacademy.dev"
}
