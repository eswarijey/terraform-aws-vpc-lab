project_name       = "vpc-lab"
environment        = "dev"
aws_region         = "us-east-1"
aws_profile        = "terraform-role"
vpc_cidr           = "10.0.0.0/16"
enable_nat_gateway = true
enable_private_ec2 = true

tags = {
  Environment = "dev"
  ManagedBy   = "Terraform"
}
