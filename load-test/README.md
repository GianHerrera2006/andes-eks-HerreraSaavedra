# Prueba de carga

```bash
# Terminal 1: observar el HPA
kubectl get hpa -n andes-prod -w
# Terminal 2: observar pods
kubectl get pods -n andes-prod -w
# Terminal 3: lanzar la carga
k6 run -e BASE_URL=http://<URL-DEL-ALB> load-test/load.js
```

Alternativa con hey: `hey -z 3m -c 50 http://<URL-DEL-ALB>/api/load?ms=80`
