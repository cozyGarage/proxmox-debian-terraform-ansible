output "vm_id" {
  description = "Proxmox VM ID."
  value       = proxmox_virtual_environment_vm.debian.vm_id
}

output "vm_name" {
  description = "Proxmox VM name."
  value       = proxmox_virtual_environment_vm.debian.name
}

output "node_name" {
  description = "Proxmox node hosting the VM."
  value       = proxmox_virtual_environment_vm.debian.node_name
}

output "ipv4_addresses" {
  description = "IPv4 addresses reported by the QEMU guest agent (may be empty until agent starts)."
  value       = proxmox_virtual_environment_vm.debian.ipv4_addresses
}

output "ansible_host" {
  description = "Suggested Ansible inventory host value (first reported IPv4 or vm_name)."
  value = length(proxmox_virtual_environment_vm.debian.ipv4_addresses) > 0 ? (
    proxmox_virtual_environment_vm.debian.ipv4_addresses[0]
  ) : proxmox_virtual_environment_vm.debian.name
}
