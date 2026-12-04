#!/usr/bin/env bash
# Bucle de curl para demostrar actualización sin cortes (Fase 8).
# Uso: ./scripts/curl-loop.sh http://<URL-DEL-ALB>/api/products
URL="${1:?uso: curl-loop.sh <url>}"
while true; do
  CODE=$(curl -s -o /tmp/resp.json -w '%{http_code}' --max-time 3 "$URL" || echo "ERR")
  echo "$(date +%T)  HTTP ${CODE}  $(head -c 60 /tmp/resp.json | tr -d '\n')"
  sleep 0.5
done
