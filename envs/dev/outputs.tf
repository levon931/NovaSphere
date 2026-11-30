output "alb_dns_name" {
  value = module.web.alb_dns_name
}
output "vpc_id" {
  value = module.vpc.vpc_id
}
output "target_group_arn" {
  value = module.web.target_group_arn
}
output "asg_name" {
  value = module.web.asg_name
}
