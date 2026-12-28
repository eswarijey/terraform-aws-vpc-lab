module "security_groups" {
  source = "git::https://github.com/eswarijey/terraform-aws-security-groups.git?ref=v1.0.0"

  name_prefix = "${var.project_name}-${var.environment}"
  vpc_id      = module.vpc.id
  tags        = var.tags
}
