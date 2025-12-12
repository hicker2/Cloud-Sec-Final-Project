variable "region" {
  type    = string
  default = "us-east-2"
}

variable "db_password" {
  type        = string
  description = "Password for database"
  sensitive   = true
}

module "customer" {
  source = "../modules/"

  environment = "staging"
  env_dns_suffix = "stg"
  region      = var.region
  db_password = "${var.db_password}"

  vpc_cidr = "10.112.32.0/20"

  web_subnets = {
    a = "10.112.32.0/24"
    b = "10.112.36.0/24"
  }
  app_subnets = {
    a = "10.112.33.0/24"
    b = "10.112.37.0/24"
  }
  data_subnets = {
    a = "10.112.34.0/24"
    b = "10.112.38.0/24"
  }
}

output "customer_web_a_subnet_cidr" {
  value = module.customer.customer_web_subnet_cidrs["a"]
}
output "customer_app_a_subnet_cidr" {
  value = module.customer.customer_app_subnet_cidrs["a"]
}
output "customer_app_b_subnet_cidr" {
  value = module.customer.customer_app_subnet_cidrs["b"]
}
output "customer_data_a_subnet_cidr" {
  value = module.customer.customer_data_subnet_cidrs["a"]
}
output "customer_data_b_subnet_cidr" {
  value = module.customer.customer_data_subnet_cidrs["b"]
}
output "customer_web_a_ec2_public_ip" {
  value = module.customer.customer_web_ec2_public_ip["a"]
}
output "customer_web_b_ec2_public_ip" {
  value = module.customer.customer_web_ec2_public_ip["b"]
}
output "customer_app_a_ec2_private_ip" {
  value = module.customer.customer_app_ec2_private_ip["a"]
}
output "customer_app_b_ec2_private_ip" {
  value = module.customer.customer_app_ec2_private_ip["b"]
}
output "customer_data_a_ec2_private_ip" {
  value = module.customer.customer_data_a_ec2_private_ip
}
output "customer_database_endpoint" {
  value = module.customer.customer_database_endpoint
}