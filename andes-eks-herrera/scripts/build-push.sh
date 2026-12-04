#!/usr/bin/env bash
# Uso: ./scripts/build-push.sh <api|frontend> <tag>      ej: ./scripts/build-push.sh api v1.0.0
set -euo pipefail
APP="${1:?uso: build-push.sh <api|frontend> <tag>}"
TAG="${2:?falta la etiqueta, ej: v1.0.0}"
REGION="${AWS_REGION:-us-east-1}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
REGISTRY="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker build --build-arg APP_VERSION="$TAG" -t "${REGISTRY}/andes-${APP}:${TAG}" "apps/${APP}"
docker push "${REGISTRY}/andes-${APP}:${TAG}"
echo "Publicado: ${REGISTRY}/andes-${APP}:${TAG}"
