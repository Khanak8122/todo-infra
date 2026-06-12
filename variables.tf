variable "region" {
  description = "AWS region to deploy in"
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name of SSH key pair in AWS"
  default     = "todo-app"
}

variable "app_name" {
  description = "Application name used for tagging resources"
  default     = "todo-app"
}