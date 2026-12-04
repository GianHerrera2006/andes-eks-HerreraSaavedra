# infra/

Terraform: VPC, EKS (managed node group, OIDC/IRSA, add-ons), ECR, rol OIDC de GitHub Actions,
metrics-server y AWS Load Balancer Controller (Helm).

```bash
cp terraform.tfvars.example terraform.tfvars   # edita tus datos
terraform init && terraform apply
```
