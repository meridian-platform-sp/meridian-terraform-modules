output "url" {
  description = "Web address of the app"
  value       = "http://${aws_lb.this.dns_name}"
}

output "app_security_group_id" {
  description = "Security group of the app servers (the database will allow this)"
  value       = aws_security_group.app.id
}
