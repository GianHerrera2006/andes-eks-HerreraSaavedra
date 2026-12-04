variable "region" {
  type    = string
  default = "us-east-1"
}

variable "apellido" {
  description = "Tu apellido en minúsculas, sin tildes ni espacios (ej: quispe). Se usa en el nombre del clúster."
  type        = string
}

variable "alumno" {
  description = "Valor de la etiqueta Alumno, formato apellido-nombre (ej: quispe-juan)."
  type        = string
}

variable "k8s_version" {
  description = "Versión de Kubernetes con soporte estándar vigente en EKS."
  type        = string
  default     = "1.36"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "node_instance_types" {
  description = "Tipos elegibles en capa gratuita: c7i-flex.large (recomendado) o t3.small."
  type        = list(string)
  default     = ["c7i-flex.large"]
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 3
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "github_repo" {
  description = "Repositorio de GitHub que puede asumir el rol del pipeline, formato usuario/repo."
  type        = string
}

variable "create_github_oidc_provider" {
  description = "Pon false si tu cuenta ya tiene el proveedor OIDC de GitHub."
  type        = bool
  default     = true
}

variable "app_namespace" {
  type    = string
  default = "andes-prod"
}
