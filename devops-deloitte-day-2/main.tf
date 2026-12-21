terraform { # terraform block . Need to mention the version of the block
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
   backend "s3" {
    bucket = "alok-aws-s3-devops"
    key    = "dev-2/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = "us-east-1"
}


resource "aws_instance" "alok-aws-instance" {

    ami           = "ami-0bea84de378110048"
    instance_type = "t2.medium"
    tags = {
      name = "alok-aws-instace-12345"
    }
  
}

