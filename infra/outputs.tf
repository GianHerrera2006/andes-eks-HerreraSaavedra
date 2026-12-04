output "cluster_name" { value = module.eks.cluster_name }
output "region" { value = var.region }
output "vpc_id" { value = module.vpc.vpc_id }
output "ecr_api_url" { value = aws_ecr_repository.app["andes-api"].repository_url }
output "ecr_frontend_url" { value = aws_ecr_repository.app["andes-frontend"].repository_url }
output "github_actions_role_arn" { value = aws_iam_role.github_actions.arn }
output "account_id" { value = data.aws_caller_identity.current.account_id }
output "update_kubeconfig" {
  value = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}
