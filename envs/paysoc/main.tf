provider "aws" {
  region = "ap-south-2"
}

module "vpc" {
  source = "../../modules/vpc"

  project_name = "paysoc-vpc"

  vpc_cidr = "10.0.0.0/20"

  azs = [
    "ap-south-2a",
    "ap-south-2b"
  ]

  public_subnet_cidrs = [
    "10.0.0.0/22",
    "10.0.4.0/22"
  ]

  private_subnet_cidrs = [
    "10.0.8.0/22",
    "10.0.12.0/22"
  ]
}
module "ec2" {
  source = "../../modules/ec2"

  project_name = "paysoc_test_1"

  ami_id   = "ami-0684f2e4891088847"  # replace with valid ARM AMI
  subnet_id = "subnet-0cf832d2166ea4ae4"
  key_name  = "hyd-pem"
}
