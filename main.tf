resource "aws_iam_role" "ec2_role" {
  name = "web-ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "web-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_instance" "web" {
  #checkov:skip=CKV_AWS_126:Detailed monitoring disabled to avoid extra CloudWatch cost
  ami                  = "ami-0c55b159cbfafe1f0"
  instance_type        = "t3.micro"
  ebs_optimized        = true
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    encrypted = true
  }
}
