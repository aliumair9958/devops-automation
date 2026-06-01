terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Key pair
resource "aws_key_pair" "cicd_key" {
  key_name   = "cicd-key"
  public_key = file("~/.ssh/cicd-key.pub")
}

# Security Group
resource "aws_security_group" "cicd_sg" {
  name        = "cicd-server-sg"
  description = "Security group for CI/CD server"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP"
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Jenkins"
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Flask App"
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Grafana"
  }

  ingress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Prometheus"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cicd-server-sg"
  }
}

# EC2 Instance
resource "aws_instance" "cicd_server" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.cicd_key.key_name
  vpc_security_group_ids = [aws_security_group.cicd_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    apt update -y
    apt install -y docker.io python3 python3-pip
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ubuntu
  EOF

  tags = {
    Name = "cicd-server"
  }
}

# Elastic IP
resource "aws_eip" "cicd_eip" {
  instance = aws_instance.cicd_server.id
  domain   = "vpc"

  tags = {
    Name = "cicd-server-eip"
  }
}

# SNS Topic for CloudWatch Alerts
resource "aws_sns_topic" "alerts" {
  name = "cicd-server-alerts"
}

# Email subscription
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# CloudWatch CPU Alert
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "cicd-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "120"
  statistic           = "Average"
  threshold           = "70"
  alarm_description   = "CPU usage above 70%"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    InstanceId = aws_instance.cicd_server.id
  }
}

# CloudWatch Disk Alert (via CloudWatch Agent)
resource "aws_cloudwatch_metric_alarm" "disk_high" {
  alarm_name          = "cicd-disk-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "disk_used_percent"
  namespace           = "CWAgent"
  period              = "120"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "Disk usage above 80%"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    InstanceId = aws_instance.cicd_server.id
    path       = "/"
    fstype     = "ext4"
  }
}