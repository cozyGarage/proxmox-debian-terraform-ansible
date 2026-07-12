terraform {
  required_version = ">= 1.5.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.68.0"
    }
  }
}

provider "proxmox" {
  endpoint  = var.pm_api_url
  api_token = "${var.pm_user}!${var.pm_token_id}=${var.pm_token_secret}"
  insecure  = var.pm_insecure_tls

  ssh {
    agent    = true
    username = "root"
  }
}

variable "pm_api_url" {
  description = "Proxmox API endpoint, e.g. https://pve.example.com:8006/api2/json"
  type        = string
}

variable "pm_user" {
  description = "Proxmox user for API token auth, e.g. terraform@pam"
  type        = string
}

variable "pm_token_id" {
  description = "Proxmox API token ID (without user prefix)."
  type        = string
}

variable "pm_token_secret" {
  description = "Proxmox API token secret."
  type        = string
  sensitive   = true
}

variable "pm_insecure_tls" {
  description = "Skip TLS verification for lab clusters with self-signed certificates."
  type        = bool
  default     = false
}

variable "node_name" {
  description = "Target Proxmox node."
  type        = string
}

variable "template_vm_id" {
  description = "Debian 12 cloud-init template VM ID."
  type        = number
}

variable "vm_name" {
  description = "Name for the new VM."
  type        = string
  default     = "debian12-hardened"
}

variable "ssh_public_key" {
  description = "SSH public key for cloud-init user (key-only login)."
  type        = string
}

variable "cloud_init_user" {
  description = "Cloud-init username."
  type        = string
  default     = "debian"
}

variable "ipv4_address" {
  description = "Optional static IPv4 CIDR. Leave empty for DHCP."
  type        = string
  default     = null
}

variable "ipv4_gateway" {
  description = "Gateway when using static IPv4."
  type        = string
  default     = null
}

module "debian_vm" {
  source = "../../modules/debian-vm"

  vm_name          = var.vm_name
  node_name        = var.node_name
  template_vm_id   = var.template_vm_id
  ssh_public_key   = var.ssh_public_key
  cloud_init_user  = var.cloud_init_user
  ipv4_address     = var.ipv4_address
  ipv4_gateway     = var.ipv4_gateway
}

output "vm_id" {
  value = module.debian_vm.vm_id
}

output "ansible_host" {
  value       = module.debian_vm.ansible_host
  description = "Use this value in ansible/inventory after the guest agent reports an IP."
}
