data "aws_availability_zones" "available" {
  state = "available"
  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}
module "vpc" {
  source                  = "terraform-aws-modules/vpc/aws"
  version                 = "5.21.0"
  name                    = "nova-${var.environment}"
  cidr                    = var.vpc_cidr
  azs                     = slice(sort(data.aws_availability_zones.available.names), 0, 2)
  public_subnets          = [for i in range(2) : cidrsubnet(var.vpc_cidr, 8, i)]
  map_public_ip_on_launch = true
  enable_nat_gateway      = false
  enable_dns_hostnames    = true
}
