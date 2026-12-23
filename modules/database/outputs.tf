output "address" {
  description = "Host name of the database (only works from inside the VPC)"
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Port the database listens on"
  value       = aws_db_instance.this.port
}

output "database_name" {
  description = "Name of the first database"
  value       = aws_db_instance.this.db_name
}

output "secret_arn" {
  description = "Where the password is kept in Secrets Manager (not the password itself)"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
