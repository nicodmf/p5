# Exercice 1 - Développez l'infrastructure IaC avec Terraform et automatisez la CD avec Ansible

## Étape 1  Installer l'environnement

Executable

```bash
which terraform && terraform --version
which tofu && tofu --version
```

## Étape 2 - Créez votre projet Terraform - option AWS local (via proxmox)
## Étape 3 - Configurez et déployez avec Terraform

### Commandes

```bash
# Créer le répertoire du projet
mkdir ex1/terraform
cd ex1/terraform
# Vérifier et formater la syntaxe
terraform fmt
# Initialiser Terraform (télécharge les providers)
terraform init
# Vérifier le plan d'exécution
terraform plan
# Appliquer la configuration
terraform apply
```

## Vérifications

**Après `terraform apply`, le message suivant s'affiche
```
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

et les commandes suivantes focntionnent


```bash
# Vérifier que Nginx fonctionne
curl http://localhost:8000
# ou ouvrir http://localhost:8000 dans un navigateur
# Lister les conteneurs
docker ps # tutorial-nginx doit être présent

terraform show

docker inspect `docker ps| grep tutorial-nginx | awk '{print $1}'` |grep image
docker image ls | grep xxxx
```

## Étape 4 - Installez Ansible

 Executable sur un node manager séparé

```bash
which ansible && ansible --version
```

### Étape 5 - ping avec ansible

```bash
cd ansible
ansible all -i hosts -m ping
```

### Étape 6 - Créez un playbook Ansible

La syntaxe du playbook est vérifiée

```bash
ansible-playbook --syntax-check deploy.yml
```

### Étape 7 - Exécutez le playbook Ansible

Les étapes fonctionne, le site est accessible http://192.168.1.50/

```bash
ansible-playbook -i hosts deploy.yml
```