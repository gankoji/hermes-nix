provider "hcloud" {
  token = var.hcloud_token
}

locals {
  ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
  labels = {
    app     = "hermes"
    service = "gateway"
    managed = "opentofu"
  }
}

data "hcloud_ssh_key" "root" {
  name = var.ssh_key_name
}

resource "hcloud_firewall" "hermes" {
  name   = "${var.server_name}-fw"
  labels = local.labels

  rule {
    direction  = "in"
    protocol   = "tcp"
    port       = "22"
    source_ips = var.allowed_ssh_cidrs
  }

  rule {
    direction       = "out"
    protocol        = "tcp"
    port            = "any"
    destination_ips = ["0.0.0.0/0", "::/0"]
  }

  rule {
    direction       = "out"
    protocol        = "udp"
    port            = "any"
    destination_ips = ["0.0.0.0/0", "::/0"]
  }

  rule {
    direction       = "out"
    protocol        = "icmp"
    destination_ips = ["0.0.0.0/0", "::/0"]
  }
}

resource "hcloud_server" "hermes" {
  name        = var.server_name
  image       = "ubuntu-24.04"
  server_type = var.server_type
  location    = var.location
  ssh_keys    = [data.hcloud_ssh_key.root.id]
  labels      = local.labels
  backups     = false

  firewall_ids = [hcloud_firewall.hermes.id]

  public_net {
    ipv4_enabled = true
    ipv6_enabled = true
  }

  user_data = file("${path.module}/nixos-infect-cloud-init.yaml")

  lifecycle {
    ignore_changes = [user_data]
  }
}
