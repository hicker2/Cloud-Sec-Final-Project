variable "region" {
  type    = string
  default = "us-east-2"
}

module "workforce" {
  source = "../modules/"

  environment = "prod"
  region      = var.region

  vpc_cidr = "10.112.48.0/20"

  web_subnets = {
    a = "10.112.48.0/24"
    b = "10.112.52.0/24"
  }
  app_subnets = {
    a = "10.112.49.0/24"
    b = "10.112.53.0/24"
  }
  data_subnets = {
    a = "10.112.50.0/24"
    b = "10.112.54.0/24"
  }
}

output "workforce_web_a_subnet_cidr" {
  value = module.workforce.workforce_web_subnet_cidrs["a"]
}
output "workforce_app_a_subnet_cidr" {
  value = module.workforce.workforce_app_subnet_cidrs["a"]
}
output "workforce_data_a_subnet_cidr" {
  value = module.workforce.workforce_data_subnet_cidrs["a"]
}
output "workforce_web_a_ec2_public_ip" {
  value = module.workforce.workforce_web_a_ec2_public_ip
}
output "workforce_app_a_ec2_private_ip" {
  value = module.workforce.workforce_app_a_ec2_private_ip
}
output "workforce_data_a_ec2_private_ip" {
  value = module.workforce.workforce_data_a_ec2_private_ip
}
