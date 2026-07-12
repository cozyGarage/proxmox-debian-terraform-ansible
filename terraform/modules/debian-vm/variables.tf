variable "vm_name" {
  description = "Name of the Proxmox VM."
  type        = string
}

variable "node_name" {
  description = "Proxmox node that hosts the VM."
  type        = string
}

variable "template_vm_id" {
  description = "VM ID of the Debian 12 cloud-init template to clone."
  type        = number
}

variable "cpu_cores" {
  description = "Number of virtual CPU cores."
  type        = number
  default     = 2
}

variable "memory_mb" {
  description = "Dedicated memory in megabytes."
  type        = number
  default     = 2048
}

variable "disk_size_gb" {
  description = "Root disk size in gigabytes."
  type        = number
  default     = 20
}

variable "datastore_id" {
  description = "Proxmox datastore for the VM disk."
  type        = string
  default     = "local-lvm"
}

variable "network_bridge" {
  description = "Linux bridge for the primary NIC."
  type        = string
  default     = "vmbr0"
}

variable "cloud_init_user" {
  description = "Cloud-init user account created on first boot."
  type        = string
  default     = "debian"
}

variable "ssh_public_key" {
  description = "SSH public key injected via cloud-init (key-only auth)."
  type        = string
}

variable "ipv4_address" {
  description = "Static IPv4 CIDR for cloud-init (e.g. 192.168.1.50/24). Leave null for DHCP."
  type        = string
  default     = null
}

variable "ipv4_gateway" {
  description = "Default gateway when using a static IPv4 address."
  type        = string
  default     = null
}

variable "tags" {
  description = "Optional Proxmox tags applied to the VM."
  type        = list(string)
  default     = ["terraform", "debian12"]
}

variable "started" {
  description = "Whether the VM should be running after creation."
  type        = bool
  default     = true
}
