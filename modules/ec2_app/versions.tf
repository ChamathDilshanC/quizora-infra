# Module: ec2_app
# Purpose: Terraform and provider version constraints.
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
}
