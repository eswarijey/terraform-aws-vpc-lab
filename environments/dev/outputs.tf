output "vpc_id" { value = module.vpc.id }
output "vpc_cidr" { value = module.vpc.cidr_block }

output "subnet_ids" { value = module.subnet.ids }

output "internet_gateway_id" { value = module.internet_gateway.id }

output "public_route_table_id" { value = module.route_tables.public_id }
output "private_app_route_table_id" { value = module.route_tables.private_app_id }
output "isolated_data_route_table_id" { value = module.route_tables.isolated_data_id }

output "nat_gateway_id" { value = one(module.nat_gateway[*].id) }
output "nat_public_ip" { value = one(module.nat_gateway[*].public_ip) }

output "security_group_ids" {
  value = module.security_groups.ids
}

output "private_instance_id" {
  value = one(module.private_ec2[*].id)
  precondition {
    condition     = !var.enable_private_ec2 || var.enable_nat_gateway
    error_message = "Enable NAT for Session Manager access in this lab."
  }
}
output "private_instance_ip" { value = one(module.private_ec2[*].private_ip) }
