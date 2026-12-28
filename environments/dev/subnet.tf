module "subnet" {
  source      = "git::https://github.com/eswarijey/terraform-aws-subnet.git?ref=v1.0.0"
  name_prefix = "${var.project_name}-${var.environment}"
  vpc_id      = module.vpc.id
  tags        = var.tags

  subnets = {
    public_a = {
      cidr_block              = "10.0.1.0/24"
      availability_zone       = "${var.aws_region}a"
      tier                    = "public"
      map_public_ip_on_launch = true
    }
    public_b = {
      cidr_block              = "10.0.2.0/24"
      availability_zone       = "${var.aws_region}b"
      tier                    = "public"
      map_public_ip_on_launch = true
    }
    app_a = {
      cidr_block              = "10.0.11.0/24"
      availability_zone       = "${var.aws_region}a"
      tier                    = "private-app"
      map_public_ip_on_launch = false
    }
    app_b = {
      cidr_block              = "10.0.12.0/24"
      availability_zone       = "${var.aws_region}b"
      tier                    = "private-app"
      map_public_ip_on_launch = false
    }
    data_a = {
      cidr_block              = "10.0.21.0/24"
      availability_zone       = "${var.aws_region}a"
      tier                    = "isolated-data"
      map_public_ip_on_launch = false
    }
    data_b = {
      cidr_block              = "10.0.22.0/24"
      availability_zone       = "${var.aws_region}b"
      tier                    = "isolated-data"
      map_public_ip_on_launch = false
    }
  }
}
