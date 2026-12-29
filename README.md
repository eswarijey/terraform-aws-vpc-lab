# Terraform AWS VPC lab

Follow a banking application's traffic through a two-AZ VPC in `us-east-1`. The dev configuration builds the network and security groups. You can enable a NAT gateway and one private EC2 instance to test outbound HTTPS.

## Architecture

![Two AZs with public, application and database subnets, ALB ingress and a shared NAT gateway](docs/vpc-flow.svg)

The diagram shows the target design. Terraform defines the security groups now. The ALB, application service on port 8080 and PostgreSQL database are future exercises. The optional EC2 instance runs in `app_a` for connectivity tests.

**Customer request.** A client connects to the ALB on HTTPS 443. The ALB opens a separate connection to an app on TCP 8080. The app reaches PostgreSQL over TCP 5432 using the VPC local route.

**Outbound update.** A private instance sends HTTPS traffic through the app route table to the NAT gateway in `public_a`. The public route table sends it to the internet gateway (IGW). External services see the NAT Elastic IP. Both app subnets depend on AZ A for internet access, and traffic from AZ B crosses zones.

## Dev subnets

The VPC uses `10.0.0.0/16`. Each /24 has 251 assignable IPv4 addresses. Changing the VPC range also requires updating the six CIDRs in [dev/subnet.tf](environments/dev/subnet.tf).

| Subnet | Availability Zone | CIDR | Auto-assign public IPv4 | Route table |
|---|---|---|---|---|
| public_a | us-east-1a | 10.0.1.0/24 | Yes | Public |
| public_b | us-east-1b | 10.0.2.0/24 | Yes | Public |
| app_a | us-east-1a | 10.0.11.0/24 | No | Private app |
| app_b | us-east-1b | 10.0.12.0/24 | No | Private app |
| data_a | us-east-1a | 10.0.21.0/24 | No | Isolated data |
| data_b | us-east-1b | 10.0.22.0/24 | No | Isolated data |

## Route tables

| Table | Destination | Target | When present |
|---|---|---|---|
| All three | 10.0.0.0/16 | local | Automatic |
| Public | 0.0.0.0/0 | IGW | Always |
| Private app | 0.0.0.0/0 | NAT gateway in public_a | `enable_nat_gateway = true` |
| Isolated data (main) | No default route | — | Local traffic only |

All six subnets have explicit associations. A new subnet without one inherits the main table. For example, traffic from `app_a` to `10.0.21.10` uses the more specific /16 local route even when NAT is enabled.

## Security groups

| Group | Inbound source | Outbound destination |
|---|---|---|
| ALB | TCP 443 from 0.0.0.0/0 | TCP 8080 to App SG |
| App | TCP 8080 from ALB SG | TCP 5432 to DB SG and TCP 443 to 0.0.0.0/0 |
| DB | TCP 5432 from App SG | No initiated connections |

Security groups allow replies to tracked connections. The database can reply without an outbound rule. The app's HTTPS rule permits any IPv4 destination, but reaching the internet still requires a working route. No group allows inbound SSH.

## Module reference

- [vpc](https://github.com/eswarijey/terraform-aws-vpc/tree/v1.0.0) — Creates the regional VPC.
- [subnet](https://github.com/eswarijey/terraform-aws-subnet/tree/v1.0.0) — Creates one subnet per map key.
- [internet-gateway](https://github.com/eswarijey/terraform-aws-internet-gateway/tree/v1.0.0) — Attaches an internet gateway to the VPC.
- [route-tables](https://github.com/eswarijey/terraform-aws-route-tables/tree/v1.0.0) — Associates each tier with a dedicated route table.
- [nat-gateway](https://github.com/eswarijey/terraform-aws-nat-gateway/tree/v1.0.0) — Allocates an Elastic IP and a public NAT gateway.
- [security-groups](https://github.com/eswarijey/terraform-aws-security-groups/tree/v1.0.0) — Defines ALB, app and database groups.
- [private-ec2](https://github.com/eswarijey/terraform-aws-private-ec2/tree/v1.0.0) — Launches an Amazon Linux 2023 test instance with an SSM instance profile.

## Run the lab

Use Terraform >= 1.5 and a separate AWS CLI profile for each account. [Dev](environments/dev) and [test](environments/test) use the same seven modules with separate local state. Test uses 10.1.0.0/16 and the same subnet numbering as dev. In test, replace `000000000000` in terraform.tfvars with the intended account ID and verify the `test` profile. The provider checks the account before deployment.

From the repository root, enter the environment and verify the role and account before applying. Copy the example only if you have no local variables file.

```bash
cd environments/dev
cp -n terraform.tfvars.example terraform.tfvars
aws sts get-caller-identity --profile dev
terraform init
terraform validate
```

**First deployment from empty state.** In dev, the route-tables module uses logical subnet names as keys, so a full plan works before subnet IDs exist. Review the full plan and apply normally; a targeted subnet apply is not required.

```bash
terraform plan
terraform apply
```

Test uses route-tables module v1.0.0. Run a full plan there first; if Terraform reports an invalid `for_each` argument because subnet IDs are unknown, apply the subnet module once, then plan and apply the full configuration. Skip the targeted step when the full plan succeeds or the subnets already exist in state.

```bash
terraform plan
```

If AWS reports `Resource.AlreadyAssociated`, check for an explicit subnet association outside Terraform state. Implicit main-table routing is normal. Import only a confirmed unmanaged explicit association before changing its target.

## Optional NAT test and cleanup

Set both `enable_nat_gateway` and `enable_private_ec2` to true in dev's local `terraform.tfvars`, then plan and apply again. The deployment role needs permission to create and pass the EC2 role. Allow time for the SSM agent to register.

Open EC2 → Connect → Session Manager. Run `curl -fsS https://checkip.amazonaws.com` inside the instance. Compare the response with `terraform output -raw nat_public_ip` on your workstation. A match verifies outbound translation.

NAT, public IPv4, EC2, storage and data transfer can incur charges. Set both switches to false and review the plan before applying to remove the optional resources. To remove the entire lab, confirm the account and directory, then run `terraform plan -destroy` and `terraform destroy`. Keep local state until cleanup completes.
