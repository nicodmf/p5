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
  default     = "pve"
}

# Template configuration
variable "template_name" {
  description = "Nom du template Debian à cloner"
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
  default     = "20G"
}

# Master node configuration
variable "master_cores" {
  description = "Nombre de cores CPU pour le master"
  type        = number
  default     = 1
}

variable "master_memory" {
  description = "RAM en Mo pour le master"
  type        = number
  default     = 512
}

variable "master_ip" {
  description = "Adresse IP du master"
  type        = string
  default     = "192.168.1.60"
}

# Worker nodes configuration
variable "worker_count" {
  description = "Nombre de workers"
  type        = number
  default     = 2
}

variable "worker_cores" {
  description = "Nombre de cores CPU par worker"
  type        = number
  default     = 1
}

variable "worker_memory" {
  description = "RAM en Mo par worker"
  type        = number
  default     = 512
}

variable "worker_ips" {
  description = "Adresses IP des workers"
  type        = list(string)
  default     = ["192.168.1.61", "192.168.1.62"]
}

# Network configuration
variable "network_bridge" {
  description = "Bridge réseau Proxmox"
  type        = string
  default     = "vmbr0"
}

variable "vm_netmask" {
  description = "Masque réseau (CIDR)"
  type        = string
  default     = "24"
}

variable "vm_gateway" {
  description = "Passerelle par défaut"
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
  description = "Clé SSH publique pour l'accès"
  type        = string
}
