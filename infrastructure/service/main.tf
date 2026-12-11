terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    key          = "service.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.38.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

variable "image_uri" {
  type = string
}

locals {
  instance_type = "t3.micro"
}

data "aws_vpc" "default" {
  default = true
}

data "aws_ec2_instance_type_offerings" "parking" {
  location_type = "availability-zone"

  filter {
    name   = "instance-type"
    values = [local.instance_type]
  }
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

  filter {
    name   = "availability-zone"
    values = data.aws_ec2_instance_type_offerings.parking.locations
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_security_group" "parking" {
  name   = "computacion-nube-parking"
  vpc_id = data.aws_vpc.default.id

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "parking" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = local.instance_type
  subnet_id                   = sort(data.aws_subnets.default.ids)[0]
  vpc_security_group_ids      = [aws_security_group.parking.id]
  associate_public_ip_address = true
  iam_instance_profile        = "LabInstanceProfile"
  user_data                   = templatefile("${path.module}/start.sh.tftpl", { image_uri = var.image_uri })
  user_data_replace_on_change = true

  tags = { Name = "computacion-nube-parking" }
}

output "service_url" {
  value = "http://${aws_instance.parking.public_ip}:8080"
}

output "image_uri" {
  value = var.image_uri
}
