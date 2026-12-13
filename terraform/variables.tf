variable "aws_region" {
  description = "AWS region for the demo platform."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project identifier used in resource names."
  type        = string
  default     = "fargate-platform"
}

variable "environment" {
  description = "Environment label applied to names and tags."
  type        = string
  default     = "demo"
}

variable "vpc_cidr" {
  description = "IPv4 range for the VPC."
  type        = string
  default     = "10.40.0.0/16"
}

variable "allowed_http_cidrs" {
  description = "CIDR ranges allowed to reach the demo HTTP listener. Restrict this for private demos."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "container_port" {
  description = "Port exposed by the application container."
  type        = number
  default     = 8000
}

variable "desired_count" {
  description = "Initial ECS task count."
  type        = number
  default     = 1
}

variable "min_capacity" {
  description = "Minimum ECS tasks for target tracking."
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum ECS tasks for target tracking."
  type        = number
  default     = 4
}

variable "alarm_cpu_threshold" {
  description = "Average ECS CPU percent that triggers the high-CPU alarm."
  type        = number
  default     = 80
}
