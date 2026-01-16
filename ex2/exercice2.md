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

## Étape 3 – Créez un Dashboard personnalisé avec Kibana

Créer le Dashboard

  1. Menu ≡ → Dashboard
  2. Create new dashboard

  ---
  Visualisation 1 : Donut - Répartition des verbes HTTP

  1. Cliquer Create new → Lens (ou Visualization)
  2. Lens :
    - Glisse rle champ verb au centre
    - En haut, change le type en Donut
  3. Save → Nom : Répartition verbes HTTP
  4. Coche Add to dashboard

  ---
  Visualisation 2 : Histogramme - Données envoyées par 12h

  1. Dans le dashboard, clique Create new → Lens (ou Visualization)
  2. Lens :
    - Axe X : glisse @timestamp
    - Axe Y : glisse bytes → choisis Sum
    - Cliquer sur @timestamp → Interval : 12 hours
    - Type : Bar vertical
  3. Save → Nom : Données envoyées par 12h

  ---
  Visualisation 3 : Histogramme cumulé - Top 5 requêtes par 12h

  1. Create new → Lens (ou Visualization)
  2. Lens :
    - Axe X : @timestamp → Interval 12 hours
    - Axe Y : Count
    - Break down by : request → Top values → 5
    - Type : Bar vertical stacked
  4. Save → Nom : Top 5 requêtes par 12h

  ---
  Étape 4 : Sauvegarder le Dashboard

  1. Cliquer Save en haut
  2. Nom : Dashboard Nginx HTTP
  3. Save

  ---
  Important : Période de temps

  En haut à droite, cliquer sur le sélecteur de temps et choisis :
  - Absolute → Jun 24, 2024 to Jun 25, 2024 (ou la plage des logs)

  Ou utilise Last 1 year si les données sont anciennes.