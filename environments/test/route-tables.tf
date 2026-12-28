module "route_tables" {
  source = "git::https://github.com/eswarijey/terraform-aws-route-tables.git?ref=v1.0.0"

  name_prefix         = "${var.project_name}-${var.environment}"
  vpc_id              = module.vpc.id
  internet_gateway_id = module.internet_gateway.id
  private_app_subnet_ids = [
    module.subnet.ids["app_a"],
    module.subnet.ids["app_b"]
  ]
  isolated_data_subnet_ids = [
    module.subnet.ids["data_a"],
    module.subnet.ids["data_b"]
  ]
  public_subnet_ids = [
    module.subnet.ids["public_a"],
    module.subnet.ids["public_b"]
  ]

  tags = var.tags
}
