terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "~> 2.9"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
  }
}

provider "proxmox" {
  pm_api_url          = "https://${var.proxmox_host}:8006/api2/json"
  pm_api_token_id     = var.proxmox_api_token_id
  pm_api_token_secret = var.proxmox_api_token_secret
  pm_tls_insecure     = true
}

# HAProxy Node
resource "proxmox_vm_qemu" "haproxy" {
  vmid        = 150
  name        = "p5ex3-haproxy"
  target_node = var.proxmox_node
  clone       = var.template_name

  cores   = 1
  sockets = 1
  memory  = var.haproxy_memory

  agent   = 0
  qemu_os = "other"
  scsihw  = "virtio-scsi-pci"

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

  ipconfig0 = "ip=${var.haproxy_ip}/${var.vm_netmask},gw=${var.vm_gateway}"

  ciuser     = var.ci_user
  cipassword = var.ci_password
  sshkeys    = var.ssh_public_key

  lifecycle {
    ignore_changes = [network]
  }
}

# Nginx Webserver Nodes
resource "proxmox_vm_qemu" "nginx" {
  count       = 2
  vmid        = 151 + count.index
  name        = "p5ex3-nginx-${count.index + 1}"
  target_node = var.proxmox_node
  clone       = var.template_name

  cores   = 1
  sockets = 1
  memory  = var.nginx_memory

  agent   = 0
  qemu_os = "other"
  scsihw  = "virtio-scsi-pci"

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

  ipconfig0 = "ip=${var.nginx_ips[count.index]}/${var.vm_netmask},gw=${var.vm_gateway}"

  ciuser     = var.ci_user
  cipassword = var.ci_password
  sshkeys    = var.ssh_public_key

  lifecycle {
    ignore_changes = [network]
  }
}

# Wait for VMs to boot and cloud-init to start
resource "time_sleep" "wait_for_vms" {
  depends_on = [
    proxmox_vm_qemu.haproxy,
    proxmox_vm_qemu.nginx
  ]
  create_duration = "30s"
}

# Provisioning HAProxy
resource "null_resource" "provision_haproxy" {
  depends_on = [time_sleep.wait_for_vms]

  triggers = {
    vm_id = proxmox_vm_qemu.haproxy.id
  }

  connection {
    type        = "ssh"
    user        = var.ci_user
    password    = var.ci_password
    host        = var.haproxy_ip
    timeout     = "5m"
  }

  # Wait for cloud-init to complete
  provisioner "remote-exec" {
    inline = [
      "cloud-init status --wait || true",
      "sleep 10"
    ]
  }

  # Install HAProxy
  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y haproxy"
    ]
  }
}

# Provisioning Nginx servers
resource "null_resource" "provision_nginx" {
  count      = 2
  depends_on = [time_sleep.wait_for_vms]

  triggers = {
    vm_id = proxmox_vm_qemu.nginx[count.index].id
  }

  connection {
    type        = "ssh"
    user        = var.ci_user
    password    = var.ci_password
    host        = var.nginx_ips[count.index]
    timeout     = "5m"
  }

  # Wait for cloud-init to complete
  provisioner "remote-exec" {
    inline = [
      "cloud-init status --wait || true",
      "sleep 10"
    ]
  }

  # Install Docker and run nginxdemos/hello
  provisioner "remote-exec" {
    script = "${path.module}/scripts/install-webserver.sh"
  }
}

# Generate hosts file entries
resource "local_file" "hosts_entries" {
  content  = <<-EOT
    # p5ex3 - HAProxy + Nginx
    ${var.haproxy_ip} p5ex3-haproxy haproxy
    ${var.nginx_ips[0]} p5ex3-nginx-1 nginx1
    ${var.nginx_ips[1]} p5ex3-nginx-2 nginx2
  EOT
  filename = "${path.module}/hosts.txt"
}

# Deploy HAProxy configuration
resource "null_resource" "deploy_haproxy_config" {
  depends_on = [null_resource.provision_haproxy]

  triggers = {
    config_hash = filemd5("${path.module}/haproxy.cfg")
  }

  connection {
    type        = "ssh"
    user        = var.ci_user
    password    = var.ci_password
    host        = var.haproxy_ip
    timeout     = "2m"
  }

  provisioner "file" {
    source      = "${path.module}/haproxy.cfg"
    destination = "/tmp/haproxy.cfg"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo cp /tmp/haproxy.cfg /etc/haproxy/haproxy.cfg",
      "sudo haproxy -c -f /etc/haproxy/haproxy.cfg",
      "sudo systemctl restart haproxy",
      "sudo systemctl enable haproxy"
    ]
  }
}
