output "alb_dns_name" {
  description = "Application Load Balancer DNS name. Use this to access the application."
  value       = module.compute.alb_dns_name
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.networking.vpc_id
}

output "rds_endpoint" {
  description = "RDS instance endpoint. Used by application to connect to the database."
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}

output "asg_name" {
  description = "Name of the Auto Scaling Group."
  value       = module.compute.asg_name
}
