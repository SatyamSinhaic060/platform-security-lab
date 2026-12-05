terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical official AWS account ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

data "aws_iam_instance_profile" "ssm_profile" {
  name = "Terraform"
}

resource "aws_security_group" "web_sg" {
  name        = "hardened-web-ec2-sg"
  description = "Zero inbound rules; HTTPS outbound only for SSM and package updates"

  egress {
    description = "HTTPS outbound for AWS SSM and OS updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  #checkov:skip=CKV_AWS_126:Detailed monitoring disabled to avoid extra CloudWatch cost
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  ebs_optimized          = true
  iam_instance_profile   = data.aws_iam_instance_profile.ssm_profile.name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = {
    Name        = "platform-security-lab-ec2"
    Environment = "lab"
  }
}
