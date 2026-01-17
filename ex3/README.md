# Équilibreur de charge

## Étape 1

### Prérequis

- Terraform installé
- accès Proxmox
- template debian-13-cloud

Puis créer le fichier de `terraform/terraform.tfvars` à partir de l'exemple

### Installer les noeuds

```bash
cd terraform
terraform init
terraform apply
```

Regarder la fin du output de terraform apply, une ligne apparait, elle ressemble à "Pour ajouter les entrées au fichier /etc/hosts :
  sudo sed -i '/p5ex3/d' /etc/hosts && cat ${path}/terraform/hosts.txt | sudo tee -a /etc/hosts"

Ajouter les hosts (avec la ligne fournie): 

```bash
sudo sed -i '/p5ex3/d' /etc/hosts && cat ${path}/terraform/hosts.txt | sudo tee -a /etc/hosts
```

### Points de contrôles

| Service  |         URL          |
|----------|----------------------|
| HAProxy stats | http://haproxy:8404/stats |
| Nginx 1  | http://nginx1        |
| Nginx 2  | http://nginx2        |

L'interface de controle Haproxy a `admin`/`admin` comme identifiants.




