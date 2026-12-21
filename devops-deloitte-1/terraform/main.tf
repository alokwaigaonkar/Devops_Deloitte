terraform { # terraform block . Need to mention the version of the block
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"   # instead of = we can also use > or >= or <= inside the quotes
    }
    local = {
      source = "hashicorp/local"
      version = "1.4.0"
    }
  }

  backend "s3" {
    bucket = "alok-aws-s3-devops"
    key    = "dev/terraform.tfstate"
    region = "us-east-1"
  }

}

provider "aws" { # provider block for creating any resources . followed by the type of provider
  # Configuration options
  region     = local.aws_region
}

resource "aws_s3_bucket" "alok-terraform-bucket"{
  bucket = "alok-terraform-bucket-12345t"

  tags = {
    Name        = "Alok bucket"
    Environment = "Dev"
  }
}


# resource "aws_s3_bucket" "existing"{
#   bucket = "alok-devops-s3"
# }

locals{
   content = "I change the content value"
  aws_region = "us-east-1"
}

resource "aws_instance" "alok-instance" {
  instance_type = "t3.micro"
  ami           = "ami-0bea84de378110048" # Amazon Linux 2 AMI (HVM), SSD Volume Type
}

resource "aws_instance" "name" {
  ami           = "ami-0bea84de378110048"
  instance_type = "t2.medium"
}