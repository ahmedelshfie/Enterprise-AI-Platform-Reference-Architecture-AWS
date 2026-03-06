output "cloudwatch_dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

output "sns_topic_arn" {
  description = "SNS topic ARN"
  value       = aws_sns_topic.alerts.arn
}

output "sns_topic_name" {
  description = "SNS topic name"
  value       = aws_sns_topic.alerts.name
}

output "xray_group_arn" {
  description = "X-Ray group ARN"
  # ✅ CORRECTED: Use "arn" not "group_arn"
  value       = aws_xray_group.main.arn
}

output "xray_group_name" {
  description = "X-Ray group name"
  value       = aws_xray_group.main.group_name
}

output "eventbridge_rule_arn" {
  description = "EventBridge rule ARN"
  value       = aws_cloudwatch_event_rule.daily_cleanup.arn
}