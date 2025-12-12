terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "region" {
  type        = string
  description = "AWS region"
}

provider "aws" {
  region = var.region
}


################################
# AWS Managed Prefix Lists
################################
resource "aws_ec2_managed_prefix_list" "rpi_prefixes" {
  name           = "rpi-prefixes"
  address_family = "IPv4"
  max_entries    = 13

  entry {
        cidr        = "128.113.0.0/16"
        description = "RPI prefix"
    }
  entry {
      cidr        = "128.213.0.0/16"
      description = null
  }
  entry {
      cidr        = "129.161.0.0/16"
      description = null
  }
  entry {
      cidr        = "129.5.0.0/16"
      description = null
  }
  entry {
      cidr        = "146.8.0.0/16"
      description = null
  }
  entry {
      cidr        = "192.12.91.0/24"
      description = null
  }
  entry {
      cidr        = "192.12.92.0/24"
      description = null
  }
  entry {
      cidr        = "204.145.205.0/24"
      description = null
  }
  entry {
      cidr        = "204.76.222.0/24"
      description = null
  }
  entry {
      cidr        = "204.76.223.0/24"
      description = null
  }
  entry {
      cidr        = "204.76.224.0/22"
      description = null
  }
  entry {
      cidr        = "204.76.228.0/23"
      description = null
  }
  entry {
      cidr        = "108.4.153.15/32"
      description = null
  }
}


################################
# AWS Key Pairs
################################
resource "aws_key_pair" "shared_key_pair" {
  key_name   = "shared-key-pair"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQD4/5vF6YB6byl2mrN0HwCq9gV14aeq9wlUOrPsRkDct/HqCzLveYmWi5iSipaZYfxGGwnrf5Iy98AFHnFOIBt2aHfIaQ9pyLo1HF2V3XkO60S6zYqr4jOMUJnWaXPctrLqq4no3R78ZqtAGGLNZ59AA27/XUUoLxoHcqKbt3ms0WRFbT7bHfgk9SErqqZt4wrPL6/GAL7oIbNmtPe1UVuXGRdGyKqLIuo4n38W5YumMOs7WpGO4Y1ty1+9jkTThibNFOanxYNfIm5BYtBUfz/IlyTk5vjMgQD9nBoaD4W435U5cAjObJWSVeWnF8dwVDnyaz49C3RRj2744NA9byvX"
}


################################
# AWS Route53 Hosted Zones
################################
resource "aws_route53_zone" "hicker2_fall2025_itws4961_com" {
  name = "hicker2.fall2025.itws4961.com"
}
