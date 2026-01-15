# Proxmox connection
variable "proxmox_host" {
  description = "Adresse IP du serveur Proxmox"
  type        = string
  default     = "192.168.1.100"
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

# VM configuration
variable "vm_name" {
  description = "Nom de la VM"
  type        = string
  default     = "debian-nginx"
}

variable "template_name" {
  description = "Nom du template Debian à cloner"
  type        = string
  default     = "debian-13-cloud"
}

variable "vm_cores" {
  description = "Nombre de cores CPU"
  type        = number
  default     = 1
}

variable "vm_memory" {
  description = "RAM en Mo"
  type        = number
  default     = 512
}

variable "disk_size" {
  description = "Taille du disque"
  type        = string
  default     = "10G"
}

variable "storage_name" {
  description = "Nom du stockage Proxmox"
  type        = string
  default     = "local-lvm"
}

# Network configuration
variable "network_bridge" {
  description = "Bridge réseau Proxmox"
  type        = string
  default     = "vmbr0"
}

variable "vm_ip" {
  description = "Adresse IP de la VM"
  type        = string
  default     = "192.168.1.50"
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
  default     = ""
}
