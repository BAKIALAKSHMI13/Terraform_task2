terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# ---------- Provider for Region 1 (Mumbai) ----------
provider "aws" {
  alias  = "mumbai"
  region = var.region1
}

# ---------- Provider for Region 2 (N. Virginia) ----------
provider "aws" {
  alias  = "virginia"
  region = var.region2
}

# ---------- AMI Lookup for Region 1 ----------
data "aws_ami" "al2023_r1" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  provider = aws.mumbai
}

# ---------- AMI Lookup for Region 2 ----------
data "aws_ami" "al2023_r2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  provider = aws.virginia
}

# ---------- EC2 in Mumbai ----------
resource "aws_instance" "nginx_mumbai" {
  ami           = data.aws_ami.al2023_r1.id
  instance_type = var.instance_type
  key_name      = var.key_name
  provider      = aws.mumbai

  tags = {
    Name = "nginx-instance-mumbai"
  }

  user_data = <<-EOT
              #!/bin/bash
              yum update -y
              amazon-linux-extras enable nginx1
              yum install -y nginx
              systemctl start nginx
              systemctl enable nginx
              echo "Hello from Mumbai Region" > /usr/share/nginx/html/index.html
              EOT
}

# ---------- EC2 in Virginia ----------
resource "aws_instance" "nginx_virginia" {
  ami           = data.aws_ami.al2023_r2.id
  instance_type = var.instance_type
  key_name      = var.key_name
  provider      = aws.virginia

  tags = {
    Name = "nginx-instance-virginia"
  }

  user_data = <<-EOT
              #!/bin/bash
              yum update -y
              amazon-linux-extras enable nginx1
              yum install -y nginx
              systemctl start nginx
              systemctl enable nginx
              echo "Hello from Virginia Region" > /usr/share/nginx/html/index.html
              EOT
}

# ---------- Outputs ----------
output "mumbai_instance_public_ip" {
  value = aws_instance.nginx_mumbai.public_ip
}

output "virginia_instance_public_ip" {
  value = aws_instance.nginx_virginia.public_ip
}
