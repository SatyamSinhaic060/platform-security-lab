import boto3

# Boto3 automatically reads ~/.aws/credentials, environment variables, or an EC2 IAM Role
s3 = boto3.client("s3")
