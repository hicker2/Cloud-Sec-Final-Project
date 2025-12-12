output "workforce_web_subnet_cidrs" {
  value = { for k, s in aws_subnet.workforce_web : k => s.cidr_block }
}

output "workforce_app_subnet_cidrs" {
  value = { for k, s in aws_subnet.workforce_app : k => s.cidr_block }
}

output "workforce_data_subnet_cidrs" {
  value = { for k, s in aws_subnet.workforce_data : k => s.cidr_block }
}

output "workforce_web_a_ec2_public_ip" {
  value       = aws_instance.workforce_web_a_ec2.public_ip
}

output "workforce_app_a_ec2_private_ip" {
  value       = aws_instance.workforce_app_a_ec2.private_ip
}

output "workforce_data_a_ec2_private_ip" {
  value       = aws_instance.workforce_data_a_ec2.private_ip
}
