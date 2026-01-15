# Terraform Proxmox - VM Debian 13

Provisionnement automatique d'une VM Debian 13 (Trixie) sur Proxmox VE 7.

## Fichiers

| Fichier | Description |
|---------|-------------|
| `main.tf` | Configuration du provider Proxmox et définition de la VM |
| `variables.tf` | Déclaration des variables avec valeurs par défaut |
| `terraform.tfvars` | Valeurs des variables (credentials, IP, etc.) |
| `terraform.tfvars.example` | Exemple de configuration |
| `outputs.tf` | Valeurs de sortie après création |

## Prérequis

### Sur Proxmox

1. **Créer un token API** :
   - Datacenter → Permissions → API Tokens → Add
   - User : `root@pam`
   - Token ID : `terraform`
   - **Décocher** "Privilege Separation"
   - Noter le Token ID et Secret

2. **Créer le template Debian 13** :
```bash
cd /tmp
wget https://cloud.debian.org/images/cloud/trixie/daily/latest/debian-13-genericcloud-amd64-daily.qcow2

qm create 9000 --name debian-13-cloud --memory 512 --cores 1 --net0 virtio,bridge=vmbr0
qm set 9000 --scsihw virtio-scsi-pci
qm importdisk 9000 debian-13-genericcloud-amd64-daily.qcow2 local-lvm
qm set 9000 --scsi0 local-lvm:vm-9000-disk-0
qm set 9000 --boot order=scsi0
qm set 9000 --ide2 local-lvm:cloudinit
qm set 9000 --serial0 socket --vga serial0
qm template 9000
```

### Sur le poste local

- Terraform installé (>= 1.0)
- Clé SSH générée (`ssh-keygen -t rsa`)

## Template Proxmox

### Image utilisée

| Propriété | Valeur |
|-----------|--------|
| Image | debian-13-genericcloud-amd64-daily.qcow2 |
| Distribution | Debian 13 (Trixie) |
| Type | Cloud image (genericcloud) |
| Taille | ~350 Mo |
| Cloud-init | Oui |
| Source | https://cloud.debian.org/images/cloud/trixie/daily/latest/ |

### Variantes d'images Debian

| Image | Taille | Cloud-init | Usage |
|-------|--------|------------|-------|
| **genericcloud** | ~350 Mo | Oui | VMs cloud (Proxmox, AWS...) - recommandé |
| generic | ~600 Mo | Oui | Plus de pilotes/firmware |
| nocloud | ~350 Mo | Non | Config locale uniquement |

### Qu'est-ce que Cloud-init ?

Cloud-init est un outil de configuration automatique au premier démarrage. Il permet de :
- Créer l'utilisateur et définir le mot de passe
- Injecter la clé SSH publique
- Configurer le réseau (IP, gateway)
- Étendre automatiquement le disque

Sans cloud-init, toute cette configuration devrait être faite manuellement via la console.

## Configuration

Copier et adapter le fichier de variables :

```bash
cp terraform.tfvars.example terraform.tfvars
```

Modifier `terraform.tfvars` avec vos valeurs :
- `proxmox_api_token_id` : Token API (format: user@realm!tokenname)
- `proxmox_api_token_secret` : Secret du token
- `proxmox_node` : Nom du noeud Proxmox
- `vm_ip` : IP souhaitée pour la VM
- `ssh_public_key` : Votre clé SSH publique

## Commandes

```bash
# Initialiser Terraform (télécharge le provider)
terraform init

# Voir les changements prévus
terraform plan

# Sauvegarder le plan (optionnel, recommandé en production)
terraform plan -out=tfplan

# Créer la VM
terraform apply
# ou appliquer un plan sauvegardé
terraform apply tfplan

# Voir l'état actuel
terraform show

# Voir les outputs (IP, ID)
terraform output

# Supprimer la VM
terraform destroy

# Rafraîchir l'état (si modification manuelle sur Proxmox)
terraform refresh
```

## Connexion à la VM

```bash
ssh debian@<vm_ip>
```

L'authentification se fait par clé SSH (configurée via cloud-init).

## Configuration post-déploiement

L'installation et la configuration de Nginx se fait via **Ansible** (voir le playbook associé).

## Variables disponibles

| Variable | Description | Défaut |
|----------|-------------|--------|
| `proxmox_host` | IP du serveur Proxmox | 192.168.1.100 |
| `proxmox_api_token_id` | Token API | - |
| `proxmox_api_token_secret` | Secret du token | - |
| `proxmox_node` | Nom du noeud | pve |
| `vm_name` | Nom de la VM | debian-nginx |
| `template_name` | Template à cloner | debian-13-cloud |
| `vm_cores` | Nombre de CPU | 1 |
| `vm_memory` | RAM en Mo | 512 |
| `disk_size` | Taille disque | 10G |
| `vm_ip` | IP de la VM | 192.168.1.50 |
| `vm_gateway` | Passerelle | 192.168.1.1 |
| `ci_user` | Utilisateur cloud-init | debian |
| `ci_password` | Mot de passe cloud-init | debian |
| `ssh_public_key` | Clé SSH publique | - |

## Spécifications de la VM

| Propriété | Valeur |
|-----------|--------|
| OS | Debian 13 (Trixie) |
| RAM | 512 Mo (~170 Mo utilisés au repos) |
| CPU | 1 core |
| Disque | 10 Go |
| Réseau | IP statique via cloud-init |
| Accès | SSH par clé publique |
