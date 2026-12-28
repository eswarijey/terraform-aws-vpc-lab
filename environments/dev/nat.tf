module "nat_gateway" {
  source = "git::https://github.com/eswarijey/terraform-aws-nat-gateway.git?ref=v1.0.0"
  count  = var.enable_nat_gateway ? 1 : 0

  name             = "${var.project_name}-${var.environment}-nat-a"
  public_subnet_id = module.subnet.ids["public_a"]
  tags             = var.tags

  # depends_on = [module.internet_gateway, module.route_tables]
}

resource "aws_route" "app_internet" {
  count = var.enable_nat_gateway ? 1 : 0

  route_table_id         = module.route_tables.private_app_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = module.nat_gateway[0].id
}
