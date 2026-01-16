# Exercice 2 - Mettez en place le monitoring et le logging avec la stack ELK

##  Étape 1 – Clonez le starter, kit et démarrez l'environnement ELK

Provisionner les nodes (1 masters, 3 workers)

```bash
cd ./terraform
terraform init
terraform apply
```

Ajouter k8s, portainer et elk

```bash
cd ./ansible
ansible-playbook main.yml
```

  Accès avec répartition de charge :
  ┌────────────────────┬───────────────────────────┐
  │      Service       │            URL            │
  ├────────────────────┼───────────────────────────┤
  │ Kibana (LB)        │ http://<NODE_IP>:30561 │
  ├────────────────────┼───────────────────────────┤
  │ Elasticsearch (LB) │ http://<NODE_IP>:30920 │
  └────────────────────┴───────────────────────────┘

  Accès sans répartition de charge :
  ┌────────────────────┬───────────────────────────┐
  │      Service       │            URL            │
  ├────────────────────┼───────────────────────────┤
  │ Kibana (LB)        │ http://<NODE_IP>:30562/63 │
  ├────────────────────┼───────────────────────────┤
  │ Elasticsearch (LB) │ http://<NODE_IP>:30921/22 │
  ├────────────────────┼───────────────────────────┤
  │ Portainer          │ http://<NODE_IP>:30900 │
  └────────────────────┴───────────────────────────┘

Vérifier le cluster ES:
   - kubectl exec -n elastic elasticsearch-0 -- curl -s localhost:9200/_cluster/health?pretty
IPs des nodes: 192.168.1.60, 192.168.1.61, 192.168.1.62, 192.168.1.63

