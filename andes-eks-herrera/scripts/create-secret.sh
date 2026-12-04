#!/usr/bin/env bash
# Crea el Secret de la BD directamente en el clúster (nunca se guarda en Git).
set -euo pipefail
PASS="${DB_PASSWORD:-$(openssl rand -base64 18 | tr -d '/+=' | cut -c1-20)}"
kubectl create namespace andes-prod --dry-run=client -o yaml | kubectl apply -f -
kubectl -n andes-prod create secret generic db-credentials \
  --from-literal=POSTGRES_USER=andes \
  --from-literal=POSTGRES_PASSWORD="$PASS" \
  --from-literal=POSTGRES_DB=andes \
  --dry-run=client -o yaml | kubectl apply -f -
echo "Secret db-credentials creado en andes-prod"
