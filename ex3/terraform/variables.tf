# Proxmox connection
variable "proxmox_host" {
  description = "Adresse IP du serveur Proxmox"
  type        = string
}

variable "proxmox_api_token_id" {
  description = "Token API Proxmox (format: user@realm!token_name)"
  type        = string
}

variable "proxmox_api_token_secret" {
  description = "Secret du token API Proxmox"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Nom du noeud Proxmox"
  type        = string
  default     = "pve1"
}

# Template configuration
variable "template_name" {
  description = "Nom du template Debian a cloner"
  type        = string
  default     = "debian-13-cloud"
}

variable "storage_name" {
  description = "Nom du stockage Proxmox"
  type        = string
  default     = "local-lvm"
}

variable "disk_size" {
  description = "Taille du disque"
  type        = string
  default     = "10G"
}

# HAProxy node configuration
variable "haproxy_ip" {
  description = "Adresse IP du serveur HAProxy"
  type        = string
  default     = "192.168.1.70"
}

variable "haproxy_memory" {
  description = "RAM en Mo pour HAProxy"
  type        = number
  default     = 512
}

# Nginx nodes configuration
variable "nginx_ips" {
  description = "Adresses IP des serveurs Nginx"
  type        = list(string)
  default     = ["192.168.1.71", "192.168.1.72"]
}

variable "nginx_memory" {
  description = "RAM en Mo par serveur Nginx"
  type        = number
  default     = 1024
}

# Network configuration
variable "network_bridge" {
  description = "Bridge reseau Proxmox"
  type        = string
  default     = "vmbr0"
}

variable "vm_netmask" {
  description = "Masque reseau (CIDR)"
  type        = string
  default     = "24"
}

variable "vm_gateway" {
  description = "Passerelle par defaut"
  type        = string
  default     = "192.168.1.1"
}

# Cloud-init configuration
variable "ci_user" {
  description = "Utilisateur cloud-init"
  type        = string
  default     = "debian"
}

variable "ci_password" {
  description = "Mot de passe cloud-init"
  type        = string
  sensitive   = true
  default     = "debian"
}

variable "ssh_public_key" {
  description = "Cle SSH publique pour l'acces"
  type        = string
  default     = ""
}
