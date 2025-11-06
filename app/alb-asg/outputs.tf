output "load_balancer_dns_name" {
  description = "LoadBalancer dns name"
  value = {for k,v in module.alb : k => v.load_balancer_dns_name}
}

output "auto_scaling_group_name" {
  description = "Auto scaling group name"
  value = {for k,v in module.asg : k => v.auto_scaling_group_name}
}

output "launch_template_id" {
  description = " launch template id"
  value = {for k,v in module.asg : k => v.launch_template_id}
}