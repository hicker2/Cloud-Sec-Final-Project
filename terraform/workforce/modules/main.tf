################################
# AWS VPCs
################################
resource "aws_vpc" "workforce" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "workforce-${var.environment}"
  }
}


################################
# AWS Subnets
################################
resource "aws_subnet" "workforce_web" {
  for_each = var.web_subnets

  vpc_id            = aws_vpc.workforce.id
  cidr_block        = each.value
  availability_zone = "${var.region}${each.key}"  
  map_public_ip_on_launch = true

  tags = {
    Name = "workforce-${var.environment}-web-${each.key}-subnet"
  }
}

resource "aws_subnet" "workforce_app" {
  for_each = var.app_subnets

  vpc_id            = aws_vpc.workforce.id
  cidr_block        = each.value
  availability_zone = "${var.region}${each.key}"

  tags = {
    Name = "workforce-${var.environment}-app-${each.key}-subnet"
  }
}

resource "aws_subnet" "workforce_data" {
  for_each = var.data_subnets

  vpc_id            = aws_vpc.workforce.id
  cidr_block        = each.value
  availability_zone = "${var.region}${each.key}"

  tags = {
    Name = "workforce-${var.environment}-data-${each.key}-subnet"
  }
}


################################
# AWS Internet Gateways
################################
resource "aws_internet_gateway" "workforce" {
  vpc_id = aws_vpc.workforce.id

  tags = {
    Name = "workforce-${var.environment}-igw"
  }
}


################################
# AWS Route Tables
################################
resource "aws_route_table" "workforce_public" {
  vpc_id = aws_vpc.workforce.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.workforce.id
  }

  tags = {
    Name = "workforce-${var.environment}-public-rt"
  }
}

resource "aws_route_table" "workforce_private_a" {
  vpc_id = aws_vpc.workforce.id

  route {
    cidr_block = "0.0.0.0/0"
    network_interface_id = aws_network_interface.workforce_web_a_ec2.id
  }

  tags = {
    Name = "workforce-${var.environment}-private-a-rt"
  }
}


################################
# AWS Route Table Associations
################################
resource "aws_route_table_association" "workforce_public_web" {
  for_each = aws_subnet.workforce_web

  subnet_id      = each.value.id
  route_table_id = aws_route_table.workforce_public.id
}

resource "aws_route_table_association" "workforce_private_app_a" {
  subnet_id      = aws_subnet.workforce_app["a"].id
  route_table_id = aws_route_table.workforce_private_a.id
}

resource "aws_route_table_association" "workforce_private_data_a" {
  subnet_id      = aws_subnet.workforce_data["a"].id
  route_table_id = aws_route_table.workforce_private_a.id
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
resource "aws_security_group" "workforce_web_sg" {
  name        = "workforce-${var.environment}-web-sg"
  description = "workforce ${var.environment} Public Subnet Security Group"
  vpc_id      = aws_vpc.workforce.id
}
resource "aws_vpc_security_group_ingress_rule" "workforce_web_allow_ssh" {
  security_group_id = aws_security_group.workforce_web_sg.id
  prefix_list_id         = data.aws_ec2_managed_prefix_list.rpi_prefixes.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "workforce_web_allow_http" {
  security_group_id = aws_security_group.workforce_web_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}
resource "aws_vpc_security_group_ingress_rule" "workforce_web_allow_https" {
  security_group_id = aws_security_group.workforce_web_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}
resource "aws_vpc_security_group_ingress_rule" "workforce_web_allow_app" {
  security_group_id = aws_security_group.workforce_web_sg.id
  cidr_ipv4   = aws_subnet.workforce_app["a"].cidr_block
  ip_protocol = -1
}
resource "aws_vpc_security_group_ingress_rule" "workforce_web_allow_data" {
  security_group_id = aws_security_group.workforce_web_sg.id
  cidr_ipv4   = aws_subnet.workforce_data["a"].cidr_block
  ip_protocol = -1
}
resource "aws_vpc_security_group_egress_rule" "workforce_web_allow_egress" {
  security_group_id = aws_security_group.workforce_web_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = -1
}

resource "aws_security_group" "workforce_app_sg" {
  name        = "workforce-${var.environment}-app-sg"
  description = "workforce ${var.environment} Private App Subnet Security Group"
  vpc_id      = aws_vpc.workforce.id
}
resource "aws_vpc_security_group_ingress_rule" "workforce_app_allow_ssh" {
  security_group_id = aws_security_group.workforce_app_sg.id
  referenced_security_group_id = aws_security_group.workforce_web_sg.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "workforce_app_allow_http" {
  security_group_id = aws_security_group.workforce_app_sg.id
  referenced_security_group_id = aws_security_group.workforce_web_sg.id
  ip_protocol       = "tcp"
  from_port         = 3000
  to_port           = 3000
}
resource "aws_vpc_security_group_egress_rule" "workforce_app_allow_egress" {
  security_group_id = aws_security_group.workforce_app_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = -1
}

resource "aws_security_group" "workforce_data_sg" {
  name        = "workforce-${var.environment}-data-sg"
  description = "workforce ${var.environment} Private Database Subnet Security Group"
  vpc_id      = aws_vpc.workforce.id
}
resource "aws_vpc_security_group_ingress_rule" "workforce_data_allow_ssh" {
  security_group_id = aws_security_group.workforce_data_sg.id
  referenced_security_group_id = aws_security_group.workforce_web_sg.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "workforce_data_allow_postgres" {
  security_group_id = aws_security_group.workforce_data_sg.id
  referenced_security_group_id = aws_security_group.workforce_app_sg.id
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432
}
resource "aws_vpc_security_group_egress_rule" "workforce_data_allow_egress" {
  security_group_id = aws_security_group.workforce_data_sg.id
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
resource "aws_network_interface" "workforce_web_a_ec2" {
  subnet_id   = aws_subnet.workforce_web["a"].id
  source_dest_check = false

  security_groups = [
    aws_security_group.workforce_web_sg.id
  ]

  tags = {
    Name = "workforce-${var.environment}-web-a-eni"
  }
}
resource "aws_instance" "workforce_web_a_ec2" {
  ami = "ami-089fa808a37f31ed7"
  instance_type = "t4g.micro"
  key_name = data.aws_key_pair.shared_key_pair.key_name

  primary_network_interface {
    network_interface_id = aws_network_interface.workforce_web_a_ec2.id
  }

  tags = {
    Name = "workforce-${var.environment}-web-a-ec2"
  }

  lifecycle {
    ignore_changes = [
      source_dest_check        # Ignore changes to the source_dest_check
    ]
  }
}

resource "aws_network_interface" "workforce_app_a_ec2" {
  subnet_id   = aws_subnet.workforce_app["a"].id

  security_groups = [
    aws_security_group.workforce_app_sg.id
  ]

  tags = {
    Name = "workforce-${var.environment}-app-a-eni"
  }
}
resource "aws_instance" "workforce_app_a_ec2" {
  ami = "ami-089fa808a37f31ed7"
  instance_type = "t4g.micro"
  key_name = data.aws_key_pair.shared_key_pair.key_name

  primary_network_interface {
    network_interface_id = aws_network_interface.workforce_app_a_ec2.id
  }

  tags = {
    Name = "workforce-${var.environment}-app-a-ec2"
  }
}

resource "aws_network_interface" "workforce_data_a_ec2" {
  subnet_id   = aws_subnet.workforce_data["a"].id

  security_groups = [
    aws_security_group.workforce_data_sg.id
  ]

  tags = {
    Name = "workforce-${var.environment}-data-a-eni"
  }
}
resource "aws_instance" "workforce_data_a_ec2" {
  ami = "ami-089fa808a37f31ed7"
  instance_type = "t4g.micro"
  key_name = data.aws_key_pair.shared_key_pair.key_name

  primary_network_interface {
    network_interface_id = aws_network_interface.workforce_data_a_ec2.id
  }

  tags = {
    Name = "workforce-${var.environment}-data-a-ec2"
  }
}


################################
# AWS Route53 Hosted Zones and Records
################################
data "aws_route53_zone" "hicker2_fall2025_itws4961_com" {
  name         = "hicker2.fall2025.itws4961.com"
}

resource "aws_route53_record" "gitea" {
  zone_id = data.aws_route53_zone.hicker2_fall2025_itws4961_com.zone_id
  name    = "gitea${var.env_dns_suffix != "" ? ".${var.env_dns_suffix}" : ""}.${data.aws_route53_zone.hicker2_fall2025_itws4961_com.name}"
  type    = "A"
  ttl     = "300"
  records = [aws_instance.workforce_app_a_ec2.private_ip]
}
