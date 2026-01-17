#!/bin/bash
set -e

# Installation de Docker sur Debian
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg

# Ajout de la cle GPG Docker
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Ajout du repository Docker
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Installation de Docker
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Demarrage de Docker
sudo systemctl enable docker
sudo systemctl start docker

# Lancement du conteneur nginxdemos/hello en tache de fond
sudo docker run -d --restart=always -p 80:80 --name nginx-hello nginxdemos/hello
