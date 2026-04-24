provider "aws" {
  region = "ap-south-1"
}
terraform {
  backend "s3" {
    bucket         = "terraform-state-0403"
    key            = "dev/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-locks"
  }
}