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
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "lab8-security-group"
  }
}

resource "aws_ebs_volume" "lab8" {
  availability_zone = "us-east-1a"
  size              = 8
  type              = "gp3"
  encrypted         = false

  tags = {
    Name = "lab8-volume"
  }
}
