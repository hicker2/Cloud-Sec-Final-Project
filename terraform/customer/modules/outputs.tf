output "customer_web_subnet_cidrs" {
  value = { for k, s in aws_subnet.customer_web : k => s.cidr_block }
}

output "customer_app_subnet_cidrs" {
  value = { for k, s in aws_subnet.customer_app : k => s.cidr_block }
}

output "customer_data_subnet_cidrs" {
  value = { for k, s in aws_subnet.customer_data : k => s.cidr_block }
}

output "customer_web_ec2_public_ip" {
  value       = { for k, i in aws_instance.customer_web_ec2 : k => i.public_ip }
}

output "customer_app_ec2_private_ip" {
  value       = { for k, i in aws_instance.customer_app_ec2 : k => i.private_ip }
}

output "customer_data_a_ec2_private_ip" {
  value       = aws_instance.customer_data_a_ec2.private_ip
}

output "customer_database_endpoint" {
  value = aws_db_instance.customer_db.endpoint
}