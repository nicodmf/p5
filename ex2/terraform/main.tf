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

# K8s Master Node
resource "proxmox_vm_qemu" "k8s_master" {
  name        = "k8s-master"
  target_node = var.proxmox_node
  clone       = var.template_name

  cores   = var.master_cores
  sockets = 1
  memory  = var.master_memory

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

  ipconfig0 = "ip=${var.master_ip}/${var.vm_netmask},gw=${var.vm_gateway}"

  ciuser     = var.ci_user
  cipassword = var.ci_password
  sshkeys    = var.ssh_public_key

  lifecycle {
    ignore_changes = [network]
  }
}

# K8s Worker Nodes
resource "proxmox_vm_qemu" "k8s_workers" {
  count       = var.worker_count
  name        = "k8s-worker-${count.index + 1}"
  target_node = var.proxmox_node
  clone       = var.template_name

  cores   = var.worker_cores
  sockets = 1
  memory  = var.worker_memory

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

  ipconfig0 = "ip=${var.worker_ips[count.index]}/${var.vm_netmask},gw=${var.vm_gateway}"

  ciuser     = var.ci_user
  cipassword = var.ci_password
  sshkeys    = var.ssh_public_key

  lifecycle {
    ignore_changes = [network]
  }
}

# Generate Ansible inventory
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.tpl", {
    master_ip   = var.master_ip
    worker_ips  = var.worker_ips
    ansible_user = var.ci_user
  })
  filename = "${path.module}/../ansible/inventory.ini"
}
