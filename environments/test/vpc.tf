module "vpc" {
  source     = "git::https://github.com/eswarijey/terraform-aws-vpc.git?ref=v1.0.0"
  name       = "${var.project_name}-${var.environment}"
  cidr_block = var.vpc_cidr
  tags       = var.tags
}
