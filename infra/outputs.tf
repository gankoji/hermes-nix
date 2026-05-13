output "server_id" {
  value = hcloud_server.hermes.id
}

output "ipv4_address" {
  value = hcloud_server.hermes.ipv4_address
}

output "ipv6_address" {
  value = hcloud_server.hermes.ipv6_address
}

output "ssh_command" {
  value = "ssh root@${hcloud_server.hermes.ipv4_address}"
}

