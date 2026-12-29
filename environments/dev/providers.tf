terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
  backend "s3" {
    bucket       = "vpc-lab-tfstate-894344182427-20261229"
    key          = "terraform-aws-vpc-lab/dev/terraform.tfstate"
    region       = "us-east-1"
    profile      = "terraform-role"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}
