module "internet_gateway" {
  source = "git::https://github.com/eswarijey/terraform-aws-internet-gateway.git?ref=v1.0.0"

  name   = "${var.project_name}-${var.environment}-igw"
  vpc_id = module.vpc.id
  tags   = var.tags
}
