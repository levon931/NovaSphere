data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }
  filter {
    name   = "state"
    values = ["available"]
  }
}
module "web" {
  source                = "git::https://github.com/levon931/terraform-aws-novasphere-web.git?ref=v1.0.1"
  environment           = var.environment
  vpc_id                = module.vpc.vpc_id
  subnet_ids            = module.vpc.public_subnets
  ami_id                = data.aws_ami.al2023.id
  instance_type         = var.instance_type
  instance_profile_name = "LabInstanceProfile"
  parameter_name        = aws_ssm_parameter.application.name
  secret_revision       = aws_ssm_parameter.application.value_wo_version
  edition               = var.edition
}
