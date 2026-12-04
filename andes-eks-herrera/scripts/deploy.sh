#!/usr/bin/env bash
# Aplica todos los manifiestos. Uso: API_TAG=v1.0.0 FRONTEND_TAG=v1.0.0 ./scripts/deploy.sh
set -euo pipefail
REGION="${AWS_REGION:-us-east-1}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
export ECR_REGISTRY="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
export API_TAG="${API_TAG:-v1.0.0}"
export FRONTEND_TAG="${FRONTEND_TAG:-v1.0.0}"

kubectl apply -f k8s/00-namespace.yaml
kubectl apply -f k8s/01-storageclass.yaml
kubectl get secret db-credentials -n andes-prod >/dev/null 2>&1 || ./scripts/create-secret.sh
kubectl apply -f k8s/02-configmap.yaml
kubectl apply -f k8s/10-db.yaml
for f in k8s/20-api.yaml k8s/30-frontend.yaml; do
  envsubst '${ECR_REGISTRY} ${API_TAG} ${FRONTEND_TAG}' < "$f" | kubectl apply -f -
done
kubectl apply -f k8s/40-ingress.yaml
kubectl apply -f k8s/50-hpa.yaml

echo "Esperando a la base de datos y a la API..."
kubectl -n andes-prod rollout status statefulset/db --timeout=300s
kubectl -n andes-prod rollout status deployment/api --timeout=300s
kubectl -n andes-prod rollout status deployment/frontend --timeout=300s
echo "URL del ALB (puede tardar 2-3 min en aparecer):"
kubectl -n andes-prod get ingress andes-ingress -o jsonpath='{.status.loadBalancer.ingress[0].hostname}{"\n"}'
