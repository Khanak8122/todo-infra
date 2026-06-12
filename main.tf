provider "aws" {
  region = var.region        # ← using variable instead of hardcoded "ap-south-1"
}

resource "aws_security_group" "todo_sg" {
  name        = "${var.app_name}-sg"     # ← "todo-app-sg"
  description = "Allow SSH, HTTP and app traffic"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.app_name}-sg"
  }
}

resource "aws_instance" "todo_server" {
  ami           = "ami-0f58b397bc5c1f2e8"
  instance_type = var.instance_type      # ← using variable
  key_name      = var.key_name           # ← using variable

  vpc_security_group_ids = [aws_security_group.todo_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io docker-compose-plugin
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ubuntu
    mkdir -p /home/ubuntu/todo-app
  EOF

  tags = {
    Name        = "${var.app_name}-server"    # ← "todo-app-server"
    Environment = "production"
    ManagedBy   = "terraform"
  }
}

output "server_ip" {
  value       = aws_instance.todo_server.public_ip
  description = "Public IP — use this to SSH and open the app"
}

output "app_url" {
  value       = "http://${aws_instance.todo_server.public_ip}:3000"
  description = "URL to access the todo app"
}