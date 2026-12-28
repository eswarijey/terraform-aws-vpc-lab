module "route_tables" {
  source = "git::https://github.com/eswarijey/terraform-aws-route-tables.git?ref=v2.0.0"

  name_prefix         = "${var.project_name}-${var.environment}"
  vpc_id              = module.vpc.id
  internet_gateway_id = module.internet_gateway.id
  public_subnet_ids = {
    public_a = module.subnet.ids["public_a"]
    public_b = module.subnet.ids["public_b"]
  }

  private_app_subnet_ids = {
    app_a = module.subnet.ids["app_a"]
    app_b = module.subnet.ids["app_b"]
  }

  isolated_data_subnet_ids = {
    data_a = module.subnet.ids["data_a"]
    data_b = module.subnet.ids["data_b"]
  }

  tags = var.tags
}
