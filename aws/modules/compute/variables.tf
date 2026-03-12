variable "project_name" {
  description = "Project name used for resource naming."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC."
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of the public subnets for the load balancer."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "IDs of the private subnets for EC2 instances."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group ID for the load balancer."
  type        = string
}

variable "app_security_group_id" {
  description = "Security group ID for EC2 instances."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for EC2 instances."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "asg_min_size" {
  description = "Minimum number of instances in the Auto Scaling Group."
  type        = number
}

variable "asg_max_size" {
  description = "Maximum number of instances in the Auto Scaling Group."
  type        = number
}

variable "asg_desired_capacity" {
  description = "Desired number of instances at startup."
  type        = number
}
