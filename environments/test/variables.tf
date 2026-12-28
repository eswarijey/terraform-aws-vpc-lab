variable "project_name" { type = string }
variable "environment" { type = string }
variable "aws_region" { type = string }
variable "aws_profile" { type = string }
variable "vpc_cidr" { type = string }
variable "enable_nat_gateway" {
  description = "Create one billable NAT gateway and Elastic IP for both app subnets."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "enable_private_ec2" {
  description = "Launch a billable private EC2 instance for the NAT lab."
  type        = bool
  default     = false
}

variable "aws_account_id" {
  description = "Only allow deployments to this test AWS account."
  type        = string
}
