################################
# AWS VPCs
################################
resource "aws_vpc" "customer" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "customer-${var.environment}"
  }
}


################################
# AWS Subnets
################################
resource "aws_subnet" "customer_web" {
  for_each = var.web_subnets

  vpc_id            = aws_vpc.customer.id
  cidr_block        = each.value
  availability_zone = "${var.region}${each.key}"  
  map_public_ip_on_launch = true

  tags = {
    Name = "customer-${var.environment}-web-${each.key}-subnet"
  }
}

resource "aws_subnet" "customer_app" {
  for_each = var.app_subnets

  vpc_id            = aws_vpc.customer.id
  cidr_block        = each.value
  availability_zone = "${var.region}${each.key}"

  tags = {
    Name = "customer-${var.environment}-app-${each.key}-subnet"
  }
}

resource "aws_subnet" "customer_data" {
  for_each = var.data_subnets

  vpc_id            = aws_vpc.customer.id
  cidr_block        = each.value
  availability_zone = "${var.region}${each.key}"

  tags = {
    Name = "customer-${var.environment}-data-${each.key}-subnet"
  }
}


################################
# AWS Internet Gateways
################################
resource "aws_internet_gateway" "customer" {
  vpc_id = aws_vpc.customer.id

  tags = {
    Name = "customer-${var.environment}-igw"
  }
}


################################
# AWS Route Tables
################################
resource "aws_route_table" "customer_public" {
  vpc_id = aws_vpc.customer.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.customer.id
  }

  tags = {
    Name = "customer-${var.environment}-public-rt"
  }
}

resource "aws_route_table" "customer_private_a" {
  vpc_id = aws_vpc.customer.id

  route {
    cidr_block = "0.0.0.0/0"
    network_interface_id = aws_network_interface.customer_web_ec2["a"].id
  }

  tags = {
    Name = "customer-${var.environment}-private-a-rt"
  }
}

resource "aws_route_table" "customer_private_b" {
  vpc_id = aws_vpc.customer.id

  route {
    cidr_block = "0.0.0.0/0"
    network_interface_id = aws_network_interface.customer_web_ec2["b"].id
  }

  tags = {
    Name = "customer-${var.environment}-private-b-rt"
  }
}

################################
# AWS Route Table Associations
################################
resource "aws_route_table_association" "customer_public_web" {
  for_each = aws_subnet.customer_web

  subnet_id      = each.value.id
  route_table_id = aws_route_table.customer_public.id
}

resource "aws_route_table_association" "customer_private_app_a" {
  subnet_id      = aws_subnet.customer_app["a"].id
  route_table_id = aws_route_table.customer_private_a.id
}

resource "aws_route_table_association" "customer_private_data_a" {
  subnet_id      = aws_subnet.customer_data["a"].id
  route_table_id = aws_route_table.customer_private_a.id
}

resource "aws_route_table_association" "customer_private_app_b" {
  subnet_id      = aws_subnet.customer_app["b"].id
  route_table_id = aws_route_table.customer_private_b.id
}


################################
# AWS Managed Prefix Lists
################################
data "aws_ec2_managed_prefix_list" "rpi_prefixes" {
  name = "rpi-prefixes"
}


################################
# AWS Security Groups and Ingress/Egress Rules
################################
resource "aws_security_group" "customer_web_sg" {
  name        = "customer-${var.environment}-web-sg"
  description = "Customer ${var.environment} Public Subnet Security Group"
  vpc_id      = aws_vpc.customer.id
}
resource "aws_vpc_security_group_ingress_rule" "customer_web_allow_ssh" {
  security_group_id = aws_security_group.customer_web_sg.id
  prefix_list_id = data.aws_ec2_managed_prefix_list.rpi_prefixes.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "customer_web_allow_http" {
  security_group_id = aws_security_group.customer_web_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}
resource "aws_vpc_security_group_ingress_rule" "customer_web_allow_https" {
  security_group_id = aws_security_group.customer_web_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}
resource "aws_vpc_security_group_ingress_rule" "customer_web_allow_app" {
  security_group_id = aws_security_group.customer_web_sg.id
  cidr_ipv4   = aws_subnet.customer_app["a"].cidr_block
  ip_protocol = -1
}
resource "aws_vpc_security_group_ingress_rule" "customer_web_allow_data" {
  security_group_id = aws_security_group.customer_web_sg.id
  cidr_ipv4   = aws_subnet.customer_data["a"].cidr_block
  ip_protocol = -1
}
resource "aws_vpc_security_group_egress_rule" "customer_web_allow_egress" {
  security_group_id = aws_security_group.customer_web_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = -1
}

resource "aws_security_group" "customer_app_sg" {
  name        = "customer-${var.environment}-app-sg"
  description = "Customer ${var.environment} Private App Subnet Security Group"
  vpc_id      = aws_vpc.customer.id
}
resource "aws_vpc_security_group_ingress_rule" "customer_app_allow_ssh" {
  security_group_id = aws_security_group.customer_app_sg.id
  referenced_security_group_id = aws_security_group.customer_web_sg.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "customer_app_allow_http" {
  security_group_id = aws_security_group.customer_app_sg.id
  referenced_security_group_id = aws_security_group.customer_web_sg.id
  ip_protocol       = "tcp"
  from_port         = 8000
  to_port           = 8000
}
resource "aws_vpc_security_group_egress_rule" "customer_app_allow_egress" {
  security_group_id = aws_security_group.customer_app_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = -1
}

resource "aws_security_group" "customer_data_sg" {
  name        = "customer-${var.environment}-data-sg"
  description = "Customer ${var.environment} Private Database Subnet Security Group"
  vpc_id      = aws_vpc.customer.id
}
resource "aws_vpc_security_group_ingress_rule" "customer_data_allow_ssh" {
  security_group_id = aws_security_group.customer_data_sg.id
  referenced_security_group_id = aws_security_group.customer_web_sg.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "customer_data_allow_postgres" {
  security_group_id = aws_security_group.customer_data_sg.id
  referenced_security_group_id = aws_security_group.customer_app_sg.id
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432
}
resource "aws_vpc_security_group_egress_rule" "customer_data_allow_egress" {
  security_group_id = aws_security_group.customer_data_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = -1
}


################################
# AWS Key Pairs
################################
data "aws_key_pair" "shared_key_pair" {
  key_name = "shared-key-pair"
}


################################
# AWS Network Interfaces and EC2 Instances
################################
resource "aws_network_interface" "customer_web_ec2" {
  for_each = var.web_subnets
  subnet_id   = aws_subnet.customer_web[each.key].id
  source_dest_check = false

  security_groups = [
    aws_security_group.customer_web_sg.id
  ]

  tags = {
    Name = "customer-${var.environment}-web-${each.key}-eni"
  }
}
resource "aws_instance" "customer_web_ec2" {
  for_each = var.web_subnets
  ami = "ami-089fa808a37f31ed7"
  instance_type = "t4g.micro"
  key_name = data.aws_key_pair.shared_key_pair.key_name

  primary_network_interface {
    network_interface_id = aws_network_interface.customer_web_ec2[each.key].id
  }

  tags = {
    Name = "customer-${var.environment}-web-${each.key}-ec2"
  }

  lifecycle {
    ignore_changes = [
      source_dest_check        # Ignore changes to the source_dest_check
    ]
  }
}

resource "aws_network_interface" "customer_app_ec2" {
  for_each = var.app_subnets
  subnet_id   = aws_subnet.customer_app[each.key].id

  security_groups = [
    aws_security_group.customer_app_sg.id
  ]

  tags = {
    Name = "customer-${var.environment}-app-${each.key}-eni"
  }
}
resource "aws_instance" "customer_app_ec2" {
  for_each = var.app_subnets
  ami = "ami-089fa808a37f31ed7"
  instance_type = "t4g.micro"
  key_name = data.aws_key_pair.shared_key_pair.key_name

  primary_network_interface {
    network_interface_id = aws_network_interface.customer_app_ec2[each.key].id
  }

  tags = {
    Name = "customer-${var.environment}-app-${each.key}-ec2"
  }
}

resource "aws_network_interface" "customer_data_a_ec2" {
  subnet_id   = aws_subnet.customer_data["a"].id

  security_groups = [
    aws_security_group.customer_data_sg.id
  ]

  tags = {
    Name = "customer-${var.environment}-data-a-eni"
  }
}
resource "aws_instance" "customer_data_a_ec2" {
  ami = "ami-089fa808a37f31ed7"
  instance_type = "t4g.micro"
  key_name = data.aws_key_pair.shared_key_pair.key_name

  primary_network_interface {
    network_interface_id = aws_network_interface.customer_data_a_ec2.id
  }

  tags = {
    Name = "customer-${var.environment}-data-a-ec2"
  }
}


################################
# AWS Route53 Hosted Zones and Records
################################
data "aws_route53_zone" "hicker2_fall2025_itws4961_com" {
  name         = "hicker2.fall2025.itws4961.com"
}

resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.hicker2_fall2025_itws4961_com.zone_id
  name    = "www${var.env_dns_suffix != "" ? ".${var.env_dns_suffix}" : ""}.${data.aws_route53_zone.hicker2_fall2025_itws4961_com.name}"
  type    = "A"
  alias {
    name = aws_lb.customer_alb.dns_name
    zone_id = aws_lb.customer_alb.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "www_cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.www.domain_validation_options :
      dvo.domain_name => {
        name = dvo.resource_record_name
        type = dvo.resource_record_type
        record = dvo.resource_record_value
      }
  }

  zone_id = data.aws_route53_zone.hicker2_fall2025_itws4961_com.zone_id
  name = each.value.name
  type = each.value.type
  ttl = 60
  records = [each.value.record]
}


################################
# Amazon Relational Database Service (RDS)
################################

resource "aws_db_subnet_group" "customer_rds_subnet_group" {
  name       = "customer-${var.environment}-rds-subnet-group"
  subnet_ids = [
    aws_subnet.customer_data["a"].id,
    aws_subnet.customer_data["b"].id
  ]
}

resource "aws_db_instance" "customer_db" {
  identifier = "customer-${var.environment}-db"
  vpc_security_group_ids = [
    aws_security_group.customer_data_sg.id
  ]
  db_subnet_group_name = "customer-${var.environment}-rds-subnet-group"
  instance_class = "db.t4g.micro"
  storage_type = "gp3"
  storage_encrypted = true
  engine = "postgres"
  engine_version = "16.11"
  db_name = "appdb"
  username = "appuser"
  password_wo = var.db_password
  password_wo_version = 1
  allocated_storage = 20
  multi_az = true
  port = 5432
  license_model = "postgresql-license"
  parameter_group_name = "default.postgres16"
  option_group_name = "default:postgres-16"
  skip_final_snapshot = true
  auto_minor_version_upgrade = true
  backup_retention_period = 0
  database_insights_mode = "standard"
  iam_database_authentication_enabled = false
  ca_cert_identifier = "rds-ca-rsa2048-g1"
  deletion_protection = false
  customer_owned_ip_enabled = false
  copy_tags_to_snapshot = true
  enabled_cloudwatch_logs_exports = []
  identifier_prefix = null
  tags = {}
  tags_all = {}
}

################################
# AWS Elastic Load Balancers
################################

resource "aws_lb" "customer_alb" {
  name = "customer-${var.environment}-alb"
  internal = false
  load_balancer_type = "application"

  # Put it in your private subnets
  subnets = [
    aws_subnet.customer_web["a"].id,
    aws_subnet.customer_web["b"].id,
  ]

  security_groups = [aws_security_group.customer_web_sg.id]

  enable_deletion_protection = false
}

resource "aws_lb_listener" "customer_alb_http" {
  load_balancer_arn = aws_lb.customer_alb.arn
  port = "80"
  protocol = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port = "443"
      protocol = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "customer_alb_https" {
  load_balancer_arn = aws_lb.customer_alb.arn
  port = "443"
  protocol = "HTTPS"
  ssl_policy = "ELBSecurityPolicy-2016-08"
  certificate_arn = aws_acm_certificate_validation.www.certificate_arn

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.customer_tg.arn
  }
}

resource "aws_lb_target_group" "customer_tg" {
  name = "customer-${var.environment}-tg"
  port = 8000
  protocol = "HTTP"
  vpc_id = aws_vpc.customer.id

  target_type = "instance"

  health_check {
    enabled = true
    healthy_threshold = 3
    unhealthy_threshold = 3
    timeout = 5
    interval = 30
    matcher = "200-399"
    path = "/"
    port = "traffic-port"
  }
}

resource "aws_lb_target_group_attachment" "app" {
  for_each = var.app_subnets

  target_group_arn = aws_lb_target_group.customer_tg.arn
  target_id        = aws_instance.customer_app_ec2[each.key].id
  port             = 8000
}

################################
# AWS ACM Certificates
################################

resource "aws_acm_certificate" "www" {
  domain_name = "www${var.env_dns_suffix != "" ? ".${var.env_dns_suffix}" : ""}.hicker2.fall2025.itws4961.com"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate_validation" "www" {
  certificate_arn = aws_acm_certificate.www.arn
  validation_record_fqdns = [
    for record in aws_route53_record.www_cert_validation : record.fqdn
  ]
}
