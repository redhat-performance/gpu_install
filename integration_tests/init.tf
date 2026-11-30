terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "4.37.0"
    }
  }
}

variable "region" {
  default = "us-east-1"
  description = "AWS region to use"
  type = string
}
provider "aws" {
  region = var.region
  profile = "default"
}

variable "keyname" {
    description = "Name of the AWS key to use, must be in the target region (default us-east-1)"
    type = string
}

data "aws_ami" "rhel" {
  most_recent = true
  filter {
    name   = "name"
    values = ["RHEL-9.8.0_HVM-*"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/*/*24.04*-server*"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}


resource "aws_default_vpc" "def_vpc" {

}

resource "aws_security_group" "sec_group" {
  vpc_id      = aws_default_vpc.def_vpc.id
  name        = "gpu_install_role_testing"
  description = "allow all traffic"

  ingress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
}

resource "aws_instance" "rhel-instance" {
  ami                         = data.aws_ami.rhel.id
  instance_type               = "g6.xlarge"
  key_name                    = var.keyname
  associate_public_ip_address = true
  security_groups             = [aws_security_group.sec_group.name]
  root_block_device {
    volume_size = 1024
  }
}

resource "aws_instance" "ubuntu-instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "g6.xlarge"
  key_name                    = var.keyname
  associate_public_ip_address = true
  security_groups             = [aws_security_group.sec_group.name]
  root_block_device {
    volume_size = 1024
  }
}

output "rheldnsname" {
  value = aws_instance.rhel-instance.public_dns
}

output "ubuntudnsname" {
  value = aws_instance.ubuntu-instance.public_dns
}
