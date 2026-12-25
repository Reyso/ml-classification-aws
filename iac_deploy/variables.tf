variable "bucket_name" {
  type        = string
  description = "Nome do bucket no s3"
}

variable "high_availability" {
  type        = bool
  description = "Se ativo, cria mais instancias do mesmo recurso"
  default     = false
}

variable "n_instance" {
  type        = number
  description = "Numero de instancias de um recursos, se 'high_availability' estiver ativo"
  default     = 1
}

variable "ami_id" {
  type        = string
  description = "AMI da EC2"
}

variable "instance_type" {
  type        = string
  description = "Tipo da instancia"
  default     = "t3.micro"
}

variable "region" {
  type        = string
  description = "Regio da instancia EC2"
  default     = "us-east-2"
}

variable "allowed_cidr" {
  type = string
  description = "Rede autorizada a acessar a aplicacao, por exemplo seu IP publico /32"
  validation {
    condition = can(cidrnetmask(var.allowed_cidr)) && var.allowed_cidr != "0.0.0.0/0"
    error_message = "Informe um CIDR IPv4 restrito, diferente de 0.0.0.0/0."
  }
}
