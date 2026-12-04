# Fase 1: VPC 10.0.0.0/16, 2 AZ, 2 subredes públicas + 2 privadas, IGW y UN solo NAT Gateway.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.16"

  name = "${local.cluster_name}-vpc"
  cidr = var.vpc_cidr
  azs  = local.azs

  public_subnets  = [for i in range(2) : cidrsubnet(var.vpc_cidr, 8, i)]      # 10.0.0.0/24, 10.0.1.0/24
  private_subnets = [for i in range(2) : cidrsubnet(var.vpc_cidr, 8, i + 10)] # 10.0.10.0/24, 10.0.11.0/24

  enable_nat_gateway   = true
  single_nat_gateway   = true # ahorro de créditos: un solo NAT para todo el clúster
  enable_dns_hostnames = true
  enable_dns_support   = true

  # Etiquetas que usa el AWS Load Balancer Controller para descubrir subredes
  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
  }
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }
}
