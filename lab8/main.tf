terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "lab8" {
  name        = "lab8-security-group"
  description = "Security group for Lab 8"

  ingress {
    description = "Allow SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["203.0.113.10/32"]
  }

  tags = {
    Name = "lab8-security-group"
  }
}

# Justification: Default EBS encryption is sufficient for this temporary lab.
# No sensitive data is stored and custom key management is unnecessary.
# Author: Ritul Sunil Chavda
# Date: 2026-12-13
#tfsec:ignore:aws-ec2-volume-encryption-customer-key
resource "aws_ebs_volume" "lab8" {
  availability_zone = "us-east-1a"
  size              = 8
  type              = "gp3"
  encrypted         = true

  tags = {
    Name = "lab8-volume"
  }
}
