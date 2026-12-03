terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

data "aws_subnet" "default" {
  for_each = toset(data.aws_subnets.default.ids)
  id       = each.value
}

data "aws_ec2_instance_type_offerings" "selected" {
  location_type = "availability-zone"

  filter {
    name   = "instance-type"
    values = [var.instance_type]
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  eligible_subnets = sort([
    for subnet in data.aws_subnet.default : subnet.id
    if contains(data.aws_ec2_instance_type_offerings.selected.locations, subnet.availability_zone)
  ])
}

resource "aws_security_group" "host" {
  name_prefix = "clo835-hpa-host-"
  description = "SSH to the project host from one public IPv4 address"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from the configured public IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "host" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = try(local.eligible_subnets[0], null)
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.host.id]
  associate_public_ip_address = true
  iam_instance_profile        = var.lab_instance_profile

  user_data = replace(templatefile("${path.module}/setup-ec2.sh.tftpl", {
    project_url    = var.project_url
    project_commit = var.project_commit
  }), "\r\n", "\n")

  user_data_replace_on_change = true

  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  lifecycle {
    precondition {
      condition     = length(local.eligible_subnets) > 0
      error_message = "No default subnet offers the selected EC2 instance type in this region."
    }
  }

  tags = {
    Name = "clo835-project13-kind"
  }
}

output "public_ip" {
  description = "Public IP of the EC2 host"
  value       = aws_instance.host.public_ip
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.host.id
}
