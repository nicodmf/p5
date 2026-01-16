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

##  Étape 2 – Chargez l'échantillon de données

  Étapes dans Kibana

  1. Ouvrer Kibana : http://192.168.1.60:30561
  2. Menu hamburger (≡) → Machine Learning → Data Visualizer
  3. Cliquer sur Upload file
  4. Glisse ou sélectionne le fichier : samples/nginx-access.log
  5. Kibana va analyser et parser automatiquement le format
  6. Cliquer sur Import
  7. Dans le champ "Index name", entrer : nginx-access
  8. Cliquer sur Import

  Les données sont accessibles ici : http://192.168.1.60:30561/app/discover#/?_g=(time:(from:'2024-06-24T11:39:38.000Z',to:'2024-08-21T13:44:15.000Z'))&_a=(columns:!(),filters:!(),index:'28dc8910-f281-11f0-b96e-1774c22f8ebf',interval:auto,query:(language:kuery,query:''),sort:!(!('@timestamp',desc)))


