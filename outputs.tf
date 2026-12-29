output "alb_dns_name" {
  description = "Open this in a browser after apply"
  value       = aws_lb.main.dns_name
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "rds_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "asg_name" {
  value = aws_autoscaling_group.app.name
}
