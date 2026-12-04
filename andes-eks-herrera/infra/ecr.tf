# Fase 4: repositorios ECR con escaneo al subir
locals {
  ecr_repos = ["andes-frontend", "andes-api"]
}

resource "aws_ecr_repository" "app" {
  for_each             = toset(local.ecr_repos)
  name                 = each.key
  image_tag_mutability = "MUTABLE"
  force_delete         = true # permite terraform destroy aunque haya imágenes

  image_scanning_configuration {
    scan_on_push = true
  }
}
