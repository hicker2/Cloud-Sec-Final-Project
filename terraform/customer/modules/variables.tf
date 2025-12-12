variable "environment" {
  type        = string
  description = "Environment name (e.g., prod, staging)"
}

variable "region" {
  type        = string
  description = "AWS region"
}

variable "env_dns_suffix" {
  description = "Environment DNS label to insert (e.g., 'stg' for staging). Empty for prod."
  type        = string
  default     = ""
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "web_subnets" {
  type = map(string)
  description = <<EOT
Map of AZ suffix -> CIDR for web subnets.
Example: { a = "10.100.16.0/24", b = "10.100.20.0/24" }
EOT
}

variable "app_subnets" {
  type = map(string)
  description = <<EOT
Map of AZ suffix -> CIDR for app subnets.
Example: { a = "10.100.16.0/24", b = "10.100.20.0/24" }
EOT
}

variable "data_subnets" {
  type = map(string)
  description = <<EOT
Map of AZ suffix -> CIDR for data subnets.
Example: { a = "10.100.16.0/24", b = "10.100.20.0/24" }
EOT
}

variable "db_password" {
  type        = string
  description = "Password for database"
  sensitive   = true
}