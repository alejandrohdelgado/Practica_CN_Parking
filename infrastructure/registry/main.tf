terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    key          = "registry.tfstate"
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

resource "aws_ecr_repository" "parking" {
  name         = "computacion-nube"
  force_delete = true
}

output "repository_url" {
  value = aws_ecr_repository.parking.repository_url
}
