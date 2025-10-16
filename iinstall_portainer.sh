#!/bin/bash
set -e

echo "=== Instalacja Docker + Portainer ==="

# Aktualizacja systemu
sudo apt update -y && sudo apt upgrade -y

# Instalacja zależności
sudo apt install -y ca-certificates curl gnupg lsb-release

# Dodanie oficjalnego repozytorium Dockera
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/$(. /etc/os-release && echo "$ID")/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/$(. /etc/os-release && echo "$ID") \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update -y

# Instalacja Docker Engine
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Uruchomienie i autostart Dockera
sudo systemctl enable docker
sudo systemctl start docker

# Tworzenie wolumenu dla Portainera
sudo docker volume create portainer_data

# Uruchomienie Portainera (na wszystkich interfejsach sieciowych)
sudo docker run -d \
  -p 8000:8000 \
  -p 9000:9000 \
  -p 9443:9443 \
  --name portainer \
  --restart=always \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  portainer/portainer-ce:latest

echo "=== Instalacja zakończona! ==="
echo
echo "Teraz możesz wejść w przeglądarce na:"
echo "  👉  http://$(hostname -I | awk '{print $1}'):9000"
echo
echo "Przy pierwszym wejściu ustaw hasło administratora i wybierz 'Local environment'."
