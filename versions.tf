terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # Remote state (recommended): uncomment and point at your own bucket.
  # backend "s3" {
  #   bucket       = "your-tf-state-bucket"
  #   key          = "ha-vpc/terraform.tfstate"
  #   region       = "ap-south-1"
  #   dynamodb_table = "tf-locks"
  #   encrypt      = true
  # }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
      Owner       = "riddhibhure16"
    }
  }
}
