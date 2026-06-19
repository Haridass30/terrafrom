#required version of terraform
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
#provide the AWS region
provider "aws" {
  region = "ap-south-1"
}
#create a S3 bucket
resource "aws_s3_bucket" "test-buck" {
  bucket = "kaaikani-tera-test-bucket-20260619"
  tags = {
    Name        = "My bucket 290"
    Environment = "Dev"
  }
}

