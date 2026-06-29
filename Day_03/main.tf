terraform {
     backend "s3" {
    bucket  = "terraform-state-file-kaaikani-1234"   # the bucket name
    key     = "prod/terraform.tfstate"      # the file name/path inside it
    region  = "ap-south-1"                  # Mumbai region
    encrypt = true                          # scramble it for security
  }
 required_providers {
    
   aws = {
        source  = "hashicorp/aws"
        version = "~> 6.0"
    }
 }
}

provider "aws" {
  region = "ap-south-1"
}

