# andes-eks-herrera · Andes Market en Amazon EKS (S09 · AP7)

Tienda en línea de 3 capas (frontend Nginx · API Node.js · PostgreSQL) desplegada en **Amazon EKS** con
**Terraform**, expuesta con **ALB Ingress**, con **HPA**, **CI/CD con GitHub Actions (OIDC)** y logs en **CloudWatch**.

- **Estudiante:** Gian Carlos Herrera Saavedra · **Código:** (tu código de estudiante)
- **Video (5–8 min):** ENLACE_AL_VIDEO
- **Informe PDF:** [`docs/informe.pdf`](docs/informe.pdf) · **Diagrama:** [`docs/arquitectura.png`](docs/arquitectura.png)

![arquitectura](docs/arquitectura.png)

## Estructura

```
infra/           Terraform: VPC, EKS, node group, OIDC/IRSA, ECR, rol OIDC de GitHub, Helm (metrics-server, LB Controller)
apps/frontend/   Sitio estático + Dockerfile (nginx sin root)
apps/api/        API Node.js (GET/POST /api/products) + Dockerfile multi-stage sin root
k8s/             Manifiestos YAML (namespace andes-prod, db, api, frontend, ingress, hpa)
scripts/         build-push, create-secret, deploy, curl-loop, destroy, verify-clean
load-test/       Prueba de carga k6
.github/workflows/deploy.yml   Pipeline CI/CD
docs/            Informe PDF y diagrama
```

## Requisitos
AWS CLI v2, Terraform ≥ 1.6, kubectl, Helm 3, Docker, k6 (o hey), `envsubst` (paquete gettext), cuenta AWS nueva.
Configura un **AWS Budget** a 10 USD y etiqueta todo con `Proyecto=AP7` y `Alumno=<apellido-nombre>` (Terraform ya lo hace).

## Crear todo (≈ 20–25 min)

```bash
aws configure                       # o aws sso login (credenciales NUNCA al repo)

# 1) Infraestructura
cd infra
cp terraform.tfvars.example terraform.tfvars   # edita: apellido, alumno, github_repo
terraform init
terraform apply
$(terraform output -raw update_kubeconfig)     # configura kubectl
cd ..
kubectl get nodes -o wide
kubectl get pods -n kube-system
kubectl top nodes                              # metrics-server (espera ~1-2 min)

# 2) Imágenes en ECR (el ECR ya lo creó Terraform)
./scripts/build-push.sh api v1.0.0
./scripts/build-push.sh frontend v1.0.0

# 3) Aplicación (crea el Secret, aplica manifiestos y muestra la URL del ALB)
./scripts/deploy.sh
kubectl get all -n andes-prod
kubectl describe ingress andes-ingress -n andes-prod

# 4) Probar
ALB=$(kubectl get ingress andes-ingress -n andes-prod -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
curl -X POST http://$ALB/api/products -H 'Content-Type: application/json' -d '{"name":"Poncho","price":89.9}'
curl http://$ALB/api/products
# navegador: http://$ALB/
```

## Configurar el pipeline (una sola vez)
En GitHub → Settings → Secrets and variables → Actions → **Variables** (no son secretos):

| Variable | Valor |
|---|---|
| `AWS_REGION` | `us-east-1` |
| `EKS_CLUSTER` | `terraform output -raw cluster_name` |
| `AWS_ROLE_ARN` | `terraform output -raw github_actions_role_arn` |

Cada `git push` a `main` que cambie `apps/api/**` construye la imagen, la sube a ECR y actualiza el Deployment (sin llaves fijas: OIDC).

## Fase 7 · Prueba de carga y HPA
```bash
kubectl get hpa -n andes-prod -w                       # terminal 1
k6 run -e BASE_URL=http://$ALB load-test/load.js       # terminal 2 (≈4 min)
```

## Fase 8 · Actualización sin cortes y rollback
```bash
./scripts/curl-loop.sh http://$ALB/api/products        # terminal 1: debe mostrar solo HTTP 200

# Terminal 2: v1.1.0 (cambia 'version' en la respuesta; edita algo visible en apps/api/server.js si quieres)
./scripts/build-push.sh api v1.1.0
ACC=$(aws sts get-caller-identity --query Account --output text)
kubectl -n andes-prod set image deployment/api api=$ACC.dkr.ecr.us-east-1.amazonaws.com/andes-api:v1.1.0
kubectl -n andes-prod rollout status deployment/api

# v1.2.0 ROTA a propósito (la etiqueta no existe en ECR)
kubectl -n andes-prod set image deployment/api api=$ACC.dkr.ecr.us-east-1.amazonaws.com/andes-api:v1.2.0
kubectl -n andes-prod rollout status deployment/api --timeout=60s
kubectl -n andes-prod get pods                         # ErrImagePull / ImagePullBackOff
kubectl -n andes-prod describe pod <pod-nuevo>         # Events: "not found"
kubectl -n andes-prod logs <pod>                       # (si fuera CrashLoopBackOff)

# Revertir
kubectl -n andes-prod rollout undo deployment/api
kubectl -n andes-prod rollout history deployment/api
```
> La versión que ve el cliente es la etiqueta de la imagen (`version` en `/api/products`).

## Preguntas de comprensión: comandos para tus evidencias
```bash
# P2: quitar requests de CPU y ver que el HPA no calcula
kubectl -n andes-prod patch deployment api --type=json -p='[{"op":"remove","path":"/spec/template/spec/containers/0/resources/requests/cpu"}]'
kubectl -n andes-prod get hpa ; kubectl -n andes-prod describe hpa api     # <unknown> / FailedGetResourceMetric
# restaurar: ./scripts/deploy.sh

# P3: borrar el pod de la BD y verificar que los productos siguen
curl http://$ALB/api/products
kubectl -n andes-prod delete pod db-0
kubectl -n andes-prod get pods -w
curl http://$ALB/api/products
```

## Logs (CloudWatch)
Container Insights se instala como add-on (`amazon-cloudwatch-observability`). Los logs están en CloudWatch →
Log groups → `/aws/containerinsights/<cluster>/application`. También: `kubectl logs -n andes-prod deploy/api`.

## Destruir todo
```bash
./scripts/destroy.sh          # borra Ingress y PVCs (ALB y EBS) y luego terraform destroy
./scripts/verify-clean.sh     # todas las tablas deben salir vacías
```
> Destruye al terminar cada jornada. Un clúster vivo 24 h después de la entrega resta 2 puntos.

## Seguridad
Sin llaves, `.tfstate` ni Secrets en Git (`.gitignore` los excluye; el Secret se crea con `scripts/create-secret.sh`).
Nodos en subredes privadas · IRSA para LB Controller y EBS CSI · OIDC para GitHub Actions · imágenes sin root · namespace `andes-prod`.

## Notas
- Si usas `t3.small` (máx. 11 pods por nodo) los complementos pueden llenar los nodos; por eso el valor por defecto es `c7i-flex.large`.
- Bonificaciones disponibles: HTTPS con ACM (anotaciones comentadas en `k8s/40-ingress.yaml`), RDS, Cluster Autoscaler/Karpenter, GitOps.
