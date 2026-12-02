packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.3.9, < 2.0.0"
    }
  }
}

variable "base_ami" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "ami_name" {
  type = string
}

source "amazon-ebs" "web" {
  region                      = "us-east-1"
  source_ami                  = var.base_ami
  subnet_id                   = var.subnet_id
  security_group_id           = var.security_group_id
  instance_type               = var.instance_type
  associate_public_ip_address = true
  iam_instance_profile        = "LabInstanceProfile"

  communicator = "none"

  ami_name = var.ami_name

  run_tags = {
    Name = "acs730-assignment2-packer-builder"
    Lab  = "assignment2"
  }

  tags = {
    Name = var.ami_name
    Lab  = "assignment2"
  }

  snapshot_tags = {
    Name = var.ami_name
    Lab  = "assignment2"
  }
}

build {
  sources = ["source.amazon-ebs.web"]

  provisioner "shell-local" {
    environment_vars = [
      "ASSIGNMENT2_BUILDER_ID=${build.ID}",
      "ASSIGNMENT2_INDEX_HTML=${abspath("${path.root}/files/index.html")}",
      "ASSIGNMENT2_WAIT_SSM=${abspath("${path.root}/../scripts/wait-ssm.sh")}"
    ]
    script = "${path.root}/provision-web.sh"
  }
}
