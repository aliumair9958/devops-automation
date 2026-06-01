variable "aws_region" {
  description = "AWS region"
  default     = "eu-north-1"
}

variable "ami_id" {
  description = "Ubuntu 24.04 LTS AMI for eu-north-1"
  default     = "ami-067bcf851477ebb78"
}

variable "instance_type" {
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "key_name" {
  description = "Name of your AWS key pair"
  default     = "cicd-key"
}

variable "alert_email" {
  description = "Email address to receive CloudWatch alerts"
}