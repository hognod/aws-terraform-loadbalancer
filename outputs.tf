################################################################################
# Load Balancer
################################################################################

output "lb_id" {
  description = "The ID of the load balancer"
  value       = aws_lb.main.id
}

output "lb_arn" {
  description = "The ARN of the load balancer"
  value       = aws_lb.main.arn
}

output "lb_arn_suffix" {
  description = "The ARN suffix of the load balancer"
  value       = aws_lb.main.arn_suffix
}

output "lb_dns_name" {
  description = "The DNS name of the load balancer"
  value       = aws_lb.main.dns_name
}

output "lb_zone_id" {
  description = "The canonical hosted zone ID of the load balancer"
  value       = aws_lb.main.zone_id
}

################################################################################
# Target Groups
################################################################################

output "target_group_ids" {
  description = "Map of target group names to IDs"
  value       = { for k, v in aws_lb_target_group.main : k => v.id }
}

output "target_group_arns" {
  description = "Map of target group names to ARNs"
  value       = { for k, v in aws_lb_target_group.main : k => v.arn }
}

output "target_group_arn_suffixes" {
  description = "Map of target group names to ARN suffixes"
  value       = { for k, v in aws_lb_target_group.main : k => v.arn_suffix }
}

output "target_group_names" {
  description = "Map of target group names to actual names"
  value       = { for k, v in aws_lb_target_group.main : k => v.name }
}

################################################################################
# Listeners
################################################################################

output "listener_ids" {
  description = "Map of listener names to IDs"
  value       = { for k, v in aws_lb_listener.main : k => v.id }
}

output "listener_arns" {
  description = "Map of listener names to ARNs"
  value       = { for k, v in aws_lb_listener.main : k => v.arn }
}

################################################################################
# Listener Rules
################################################################################

output "listener_rule_ids" {
  description = "Map of listener rule names to IDs"
  value       = { for k, v in aws_lb_listener_rule.main : k => v.id }
}

output "listener_rule_arns" {
  description = "Map of listener rule names to ARNs"
  value       = { for k, v in aws_lb_listener_rule.main : k => v.arn }
}
