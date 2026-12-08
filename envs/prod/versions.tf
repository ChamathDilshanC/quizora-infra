# Environment: prod
# Purpose: Terraform, provider and state backend configuration.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

terraform {
  required_version = ">= 1.11, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }

  # Settings come from backend.hcl: terraform init -backend-config=backend.hcl
  backend "s3" {}
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      project     = "quizora"
      environment = "prod"
      managed_by  = "terraform"
    }
  }
}
