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

## Étape 2 - Configuration du load balancer

Modifier `terraform/haproxy.cfg` pour ajouter :
- Frontend écoutant sur le port 80
- Backend avec répartition round-robin
- Sticky sessions via cookie

Puis appliquer :

```bash
cd terraform
terraform apply
```

### Points de contrôles

| Service  |         URL          |
|----------|----------------------|
| HAProxy  | http://haproxy       |
| HAProxy stats | http://haproxy:8404/stats |

En rafraîchissant http://haproxy, la page reste sur le même backend (sticky session via cookie SERVERID).

Pour tester le round-robin sans sticky session, utiliser curl :

```bash
curl http://haproxy
curl http://haproxy
```

## Étape 3 – Configuration des règles de vérification de l'état de santé

Modifier `terraform/haproxy.cfg` pour ajouter les health checks HTTP :

- `option httpchk GET /` : vérifie via une requête HTTP
- `http-check expect status 200` : attend un code 200
- `inter 3s` : vérifie toutes les 3 secondes
- `fall 3` : 3 échecs consécutifs = serveur DOWN
- `rise 2` : 2 succès consécutifs = serveur UP

Puis appliquer :

```bash
cd terraform
terraform apply
```

## Étape 4 – Test et vérification de la réaction de HAProxy

Vérifier via http://haproxy et l'interface statistique http://haproxy:8404/stats

```bash
# Arrêter un serveur web (nginx1 ou nginx2)
ssh debian@nginx1 "sudo docker stop nginx-hello"

# Le redémarrer
ssh debian@nginx1 "sudo docker start nginx-hello"
```

Le serveur passe en DOWN après ~9s (3 × 3s) et revient UP après ~6s (2 × 3s).

Le fichier de configuration haproxy.cfg est disponible ici : [./terraform/haproxy.cfg](./terraform/haproxy.cfg)
