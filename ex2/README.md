# Stack EK (Elasticsearch + Kibana) sur Kubernetes

Déploiement d'un cluster Elasticsearch (2 nodes) et Kibana (2 nodes) sur Kubernetes, provisionné sur Proxmox via Terraform et Ansible.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        PROXMOX (Terraform)                       │
├─────────────────┬─────────────────┬─────────────────────────────┤
│   k8s-master    │  k8s-worker-1   │       k8s-worker-2          │
│  192.168.1.60   │  192.168.1.61   │       192.168.1.62          │
│    512 Mo       │     512 Mo      │         512 Mo              │
│                 │                 │                             │
│  Control Plane  │  ┌───────────┐  │  ┌───────────┐              │
│  - etcd         │  │ ES node 0 │  │  │ ES node 1 │              │
│  - api-server   │  └───────────┘  │  └───────────┘              │
│  - scheduler    │  ┌───────────┐  │  ┌───────────┐              │
│  - controller   │  │ Kibana 0  │  │  │ Kibana 1  │              │
│                 │  └───────────┘  │  └───────────┘              │
└─────────────────┴─────────────────┴─────────────────────────────┘

Anti-affinité (requiredDuringScheduling) :
- ES-0 et ES-1 ne peuvent PAS être sur le même node
- Kibana-0 et Kibana-1 ne peuvent PAS être sur le même node
- Chaque worker héberge : 1 ES + 1 Kibana
```

## Prérequis

- Proxmox VE avec un template Debian cloud-init (`debian-13-cloud`)
- Terraform >= 1.0
- Ansible >= 2.9
- Accès SSH configuré vers les VMs

## Structure du projet

```
ex2/
├── README.md
├── docker-compose.yml       # Référence (config Docker originale)
├── terraform/
│   ├── main.tf              # 3 VMs Proxmox (1 master + 2 workers)
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars     # Configuration (à adapter)
│   └── templates/
│       └── inventory.tpl    # Template inventaire Ansible
├── ansible/
│   ├── ansible.cfg
│   ├── inventory.ini        # Généré par Terraform
│   ├── site.yml             # Installation cluster K8s
│   └── deploy-elk.yml       # Déploiement stack EK
└── k8s/
    ├── namespace.yml
    ├── elasticsearch.yml    # StatefulSet ES (2 replicas)
    ├── kibana.yml           # StatefulSet Kibana (2 replicas)
    └── kustomization.yml
```

---

## Installation

### 1. Configuration

Adapter le fichier `terraform/terraform.tfvars` :

```hcl
# Proxmox
proxmox_host             = "192.168.1.100"
proxmox_api_token_id     = "root@pam!terraform"
proxmox_api_token_secret = "votre-secret"
proxmox_node             = "pve1"

# IPs des VMs
master_ip  = "192.168.1.60"
worker_ips = ["192.168.1.61", "192.168.1.62"]

# Clé SSH
ssh_public_key = "ssh-rsa AAAA..."
```

### 2. Création des VMs (Terraform)

```bash
cd terraform

# Initialiser Terraform
terraform init

# Vérifier le plan
terraform plan

# Créer les VMs
terraform apply
```

### 3. Installation de Kubernetes (Ansible)

```bash
cd ../ansible

# Vérifier la connectivité
ansible all -m ping

# Installer le cluster K8s
ansible-playbook site.yml
```

### 4. Déploiement de la stack EK

```bash
# Déployer Elasticsearch et Kibana
ansible-playbook deploy-elk.yml
```

### 5. Vérification

```bash
# Se connecter au master
ssh debian@192.168.1.60

# Vérifier les pods
kubectl get pods -n elastic

# Vérifier le cluster Elasticsearch
kubectl exec -n elastic elasticsearch-0 -- curl -s localhost:9200/_cluster/health?pretty
```

---

## Accès aux services

### Elasticsearch

| Service | URL | Description |
|---------|-----|-------------|
| Global (LB + sticky) | `http://<NODE_IP>:30920` | Load balancing avec session affinity |
| Node ES-0 direct | `http://<NODE_IP>:30921` | Accès direct au node 0 |
| Node ES-1 direct | `http://<NODE_IP>:30922` | Accès direct au node 1 |

### Kibana

| Service | URL | Description |
|---------|-----|-------------|
| Global (LB + sticky) | `http://<NODE_IP>:30561` | Load balancing avec session affinity |
| Kibana-0 direct | `http://<NODE_IP>:30562` | Accès direct à l'instance 0 |
| Kibana-1 direct | `http://<NODE_IP>:30563` | Accès direct à l'instance 1 |

> **Note** : `<NODE_IP>` peut être n'importe quelle IP du cluster : `192.168.1.60`, `192.168.1.61` ou `192.168.1.62`

### Session Affinity

Les services globaux utilisent `sessionAffinity: ClientIP` avec un timeout de 1 heure. Cela garantit qu'un client sera toujours redirigé vers le même pod pendant sa session.

---

## Sauvegarde

### Sauvegarde des données Elasticsearch

#### Option 1 : Snapshot Elasticsearch (recommandé)

```bash
# Se connecter au master
ssh debian@192.168.1.60

# Créer un répertoire de backup sur les nodes ES
kubectl exec -n elastic elasticsearch-0 -- mkdir -p /usr/share/elasticsearch/backup
kubectl exec -n elastic elasticsearch-1 -- mkdir -p /usr/share/elasticsearch/backup

# Enregistrer le repository de snapshot
kubectl exec -n elastic elasticsearch-0 -- curl -X PUT "localhost:9200/_snapshot/backup" -H 'Content-Type: application/json' -d'
{
  "type": "fs",
  "settings": {
    "location": "/usr/share/elasticsearch/backup"
  }
}'

# Créer un snapshot
kubectl exec -n elastic elasticsearch-0 -- curl -X PUT "localhost:9200/_snapshot/backup/snapshot_$(date +%Y%m%d_%H%M%S)?wait_for_completion=true"

# Lister les snapshots
kubectl exec -n elastic elasticsearch-0 -- curl -s "localhost:9200/_snapshot/backup/_all?pretty"
```

#### Option 2 : Backup des PersistentVolumes

```bash
# Identifier les PV
kubectl get pv -n elastic

# Sauvegarder les données (depuis le node Proxmox)
# Les données sont dans /var/lib/kubelet/pods/.../volumes/
```

#### Option 3 : Script de backup automatisé

Créer un CronJob Kubernetes :

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: elasticsearch-backup
  namespace: elastic
spec:
  schedule: "0 2 * * *"  # Tous les jours à 2h
  jobTemplate:
    spec:
      template:
        spec:
          containers:
          - name: backup
            image: curlimages/curl
            command:
            - /bin/sh
            - -c
            - |
              curl -X PUT "elasticsearch:9200/_snapshot/backup/snapshot_$(date +%Y%m%d_%H%M%S)?wait_for_completion=true"
          restartPolicy: OnFailure
```

### Sauvegarde de la configuration Kubernetes

```bash
# Exporter tous les manifests du namespace elastic
kubectl get all -n elastic -o yaml > backup_elastic_$(date +%Y%m%d).yaml

# Exporter les ConfigMaps et Secrets
kubectl get configmaps,secrets -n elastic -o yaml >> backup_elastic_$(date +%Y%m%d).yaml
```

### Sauvegarde des VMs Proxmox

```bash
# Depuis le serveur Proxmox
vzdump 100 101 102 --storage local --mode snapshot --compress zstd
```

---

## Destruction

### Suppression de la stack EK uniquement

```bash
# Supprimer les ressources K8s
kubectl delete -k k8s/

# Ou supprimer le namespace entier
kubectl delete namespace elastic
```

### Suppression du cluster Kubernetes

```bash
# Sur chaque worker
sudo kubeadm reset -f

# Sur le master
sudo kubeadm reset -f
```

### Destruction complète (VMs)

```bash
cd terraform

# Détruire toutes les VMs
terraform destroy
```

### Destruction sélective

```bash
# Détruire uniquement les workers
terraform destroy -target=proxmox_vm_qemu.k8s_workers

# Détruire uniquement le master
terraform destroy -target=proxmox_vm_qemu.k8s_master
```

---

## Dépannage

### Vérifier l'état du cluster K8s

```bash
kubectl get nodes
kubectl get pods -A
kubectl describe node <node-name>
```

### Vérifier l'état d'Elasticsearch

```bash
# Santé du cluster
kubectl exec -n elastic elasticsearch-0 -- curl -s localhost:9200/_cluster/health?pretty

# Nodes du cluster
kubectl exec -n elastic elasticsearch-0 -- curl -s localhost:9200/_cat/nodes?v

# Indices
kubectl exec -n elastic elasticsearch-0 -- curl -s localhost:9200/_cat/indices?v
```

### Logs des pods

```bash
# Logs Elasticsearch
kubectl logs -n elastic elasticsearch-0
kubectl logs -n elastic elasticsearch-1

# Logs Kibana
kubectl logs -n elastic kibana-0
kubectl logs -n elastic kibana-1
```

### Redémarrer un pod

```bash
# Supprimer le pod (sera recréé automatiquement)
kubectl delete pod -n elastic elasticsearch-0
```

---

## Ressources

### Par pod

| Composant | CPU (request/limit) | RAM (request/limit) | Java Heap |
|-----------|---------------------|---------------------|-----------|
| Elasticsearch | 250m / 500m | 300Mi / 400Mi | 256m |
| Kibana | 100m / 300m | 200Mi / 300Mi | - |

### Par VM

| VM | CPU | RAM | Rôle |
|----|-----|-----|------|
| k8s-master | 1 | 512 Mo | Control plane K8s |
| k8s-worker-1 | 1 | 512 Mo | ES-0 + Kibana-0 |
| k8s-worker-2 | 1 | 512 Mo | ES-1 + Kibana-1 |

### Total

- **3 VMs** : 3 CPU, 1.5 Go RAM

---

## Auteur

Projet de formation DevOps - Exercice 2
