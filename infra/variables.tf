variable "hcloud_token" {
  type        = string
  sensitive   = true
  description = "Hetzner Cloud API token."
}

variable "server_name" {
  type        = string
  default     = "hermes-gateway-01"
  description = "Hetzner server name."
}

variable "location" {
  type        = string
  default     = "hil"
  description = "Hetzner location. hil is Hillsboro, Oregon."
}

variable "server_type" {
  type        = string
  default     = "cpx21"
  description = "Hetzner server type."
}

variable "ssh_public_key_path" {
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
  description = "SSH public key to install for root login."
}

variable "ssh_key_name" {
  type        = string
  default     = "media-server-key"
  description = "Existing Hetzner SSH key name matching ssh_public_key_path."
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  default     = ["0.0.0.0/0", "::/0"]
  description = "CIDR ranges allowed to SSH to the host."
}
