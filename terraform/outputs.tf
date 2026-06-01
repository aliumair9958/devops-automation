output "elastic_ip" {
  description = "Fixed public IP of the server"
  value       = aws_eip.cicd_eip.public_ip
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.cicd_server.id
}

output "ssh_command" {
  description = "SSH command to connect"
  value       = "ssh -i ~/.ssh/cicd-key ubuntu@${aws_eip.cicd_eip.public_ip}"
}

output "sns_topic_arn" {
  description = "SNS topic ARN for CloudWatch alerts"
  value       = aws_sns_topic.alerts.arn
}

output "cloudwatch_cpu_alarm" {
  description = "CloudWatch CPU alarm name"
  value       = aws_cloudwatch_metric_alarm.cpu_high.alarm_name
}