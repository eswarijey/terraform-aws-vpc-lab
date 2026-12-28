module "private_ec2" {
  source = "git::https://github.com/eswarijey/terraform-aws-private-ec2.git?ref=v1.0.0"
  count  = var.enable_private_ec2 ? 1 : 0

  name              = "${var.project_name}-${var.environment}-app-a"
  subnet_id         = module.subnet.ids["app_a"]
  security_group_id = module.security_groups.ids["app"]
  tags              = var.tags

  depends_on = [aws_route.app_internet, module.security_groups]
}
