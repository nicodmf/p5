terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "~> 2.9"
    }
  }
}

provider "proxmox" {
  pm_api_url          = "https://${var.proxmox_host}:8006/api2/json"
  pm_api_token_id     = var.proxmox_api_token_id
  pm_api_token_secret = var.proxmox_api_token_secret
  pm_tls_insecure     = true
}

resource "proxmox_vm_qemu" "debian_vm" {
  name        = var.vm_name
  target_node = var.proxmox_node
  clone       = var.template_name

  cores   = var.vm_cores
  memory  = var.vm_memory
  sockets = 1

  agent  = 0
  scsihw = "virtio-scsi-pci"

  disk {
    storage = var.storage_name
    size    = var.disk_size
    type    = "scsi"
    slot    = 0
  }

  network {
    model  = "virtio"
    bridge = var.network_bridge
  }

  os_type = "cloud-init"

  ipconfig0 = "ip=${var.vm_ip}/${var.vm_netmask},gw=${var.vm_gateway}"

  ciuser     = var.ci_user
  cipassword = var.ci_password
  sshkeys    = var.ssh_public_key

  lifecycle {
    ignore_changes = [
      network,
    ]
  }
}

output "vm_id" {
  description = "ID de la VM"
  value       = proxmox_vm_qemu.debian_vm.id
}

output "vm_ip" {
  description = "IP de la VM"
  value       = var.vm_ip
}
