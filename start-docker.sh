#!/bin/bash

# Script de démarrage de Docker Compose (Prometheus + Grafana)

echo "========================================"
echo "Démarrage de Prometheus et Grafana"
echo "========================================"
echo ""

# Vérifier si Docker est installé
if ! command -v docker &> /dev/null; then
    echo "[ERREUR] Docker n'est pas installé"
    exit 1
fi

# Vérifier si Docker Compose est installé
if ! command -v docker-compose &> /dev/null; then
    echo "[ERREUR] Docker Compose n'est pas installé"
    exit 1
fi

# Démarrer Docker Compose
echo "[1] Lancement de Docker Compose..."
docker-compose up -d

if [ $? -eq 0 ]; then
    echo "[OK] Docker Compose a démarré avec succès"
    echo ""
    echo "Statut des conteneurs:"
    docker-compose ps
    echo ""
    echo "========================================"
    echo "URLs d'accès:"
    echo "  - Prometheus : http://localhost:9090"
    echo "  - Grafana    : http://localhost:3000"
    echo ""
    echo "Identifiants Grafana:"
    echo "  - User     : admin"
    echo "  - Password : admin"
    echo "========================================"
    echo ""
    echo "Les données seront collectées à partir de:"
    echo "  - Service-Client  : http://host.docker.internal:8080/actuator/prometheus"
    echo "  - Service-Voiture : http://host.docker.internal:8081/actuator/prometheus"
else
    echo "[ERREUR] Impossible de démarrer Docker Compose"
    exit 1
fi

