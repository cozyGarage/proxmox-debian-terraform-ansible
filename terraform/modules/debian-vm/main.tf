resource "proxmox_virtual_environment_vm" "debian" {
  name      = var.vm_name
  node_name = var.node_name
  tags      = var.tags
  started   = var.started

  clone {
    vm_id = var.template_vm_id
    full  = true
  }

  agent {
    enabled = true
  }

  cpu {
    cores = var.cpu_cores
    type  = "host"
  }

  memory {
    dedicated = var.memory_mb
  }

  network_device {
    bridge = var.network_bridge
    model  = "virtio"
  }

  disk {
    datastore_id = var.datastore_id
    file_format  = "qcow2"
    interface    = "scsi0"
    size         = var.disk_size_gb
  }

  scsi_hardware = "virtio-scsi-pci"

  operating_system {
    type = "l26"
  }

  initialization {
    datastore_id = var.datastore_id

    dynamic "ip_config" {
      for_each = var.ipv4_address != null ? [1] : []
      content {
        ipv4 {
          address = var.ipv4_address
          gateway = var.ipv4_gateway
        }
      }
    }

    user_account {
      username = var.cloud_init_user
      keys     = [trimspace(var.ssh_public_key)]
    }
  }

  lifecycle {
    ignore_changes = [
      network_device,
    ]
  }
}
