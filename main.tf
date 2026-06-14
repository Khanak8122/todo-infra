provider "aws" {
  region = var.region
}

# ── SECURITY GROUP ───────────────────────────────────────────
resource "aws_security_group" "todo_sg" {
  name        = "${var.app_name}-sg"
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

# ── EC2 INSTANCE ─────────────────────────────────────────────
resource "aws_instance" "todo_server" {
  ami           = "ami-0f58b397bc5c1f2e8"
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.todo_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io docker-compose-v2
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ubuntu
    mkdir -p /home/ubuntu/todo-app
  EOF

  tags = {
    Name        = "${var.app_name}-server"
    Environment = "production"
    ManagedBy   = "terraform"
  }
}

# ── ELASTIC IP ───────────────────────────────────────────────
# Reference the manually allocated EIP — Terraform doesn't own it
# So terraform destroy will NEVER release this IP
data "aws_eip" "todo_eip" {
  id = "eipalloc-0deb438bfcbb260a3"
}

# Just attaches/detaches the EIP to EC2 — doesn't allocate or release
resource "aws_eip_association" "todo_eip_assoc" {
  instance_id   = aws_instance.todo_server.id
  allocation_id = data.aws_eip.todo_eip.id
}

# ── OUTPUTS ──────────────────────────────────────────────────
output "server_ip" {
  value       = data.aws_eip.todo_eip.public_ip
  description = "Permanent Elastic IP — never changes"
}

output "app_url" {
  value       = "http://${data.aws_eip.todo_eip.public_ip}:3000"
  description = "URL to access the todo app"
}