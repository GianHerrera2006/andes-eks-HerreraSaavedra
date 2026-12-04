#!/usr/bin/env bash
# Destruye TODO. Primero borra Ingress y PVCs (para que AWS elimine el ALB y los volúmenes EBS)
# y después ejecuta terraform destroy.
set -uo pipefail
echo ">> Borrando Ingress (elimina el ALB)..."
kubectl delete ingress --all -n andes-prod --ignore-not-found --timeout=120s
echo ">> Borrando namespace con PVCs (elimina los volúmenes EBS)..."
kubectl delete namespace andes-prod --ignore-not-found --timeout=300s
echo ">> Esperando 60 s a que el controlador limpie el ALB..."
sleep 60
echo ">> terraform destroy"
cd infra && terraform destroy -auto-approve
