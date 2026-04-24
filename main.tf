module "vpc" {
  source = "./modules/vpc"

  vpc_cidr            = "10.0.0.0/18"
  public_subnet_cidr  = "10.0.1.0/24"
  private_subnet_cidr = "10.0.2.0/24"
}

module "security_group" {
  source = "./modules/security_group"

  vpc_id = module.vpc.vpc_id
}


module "ec2" {
  source = "./modules/ec2"

  public_subnet_id  = module.vpc.public_subnet_id
  private_subnet_id = module.vpc.private_subnet_id

  web_sg_id     = module.security_group.web_sg_id
  private_sg_id = module.security_group.private_sg_id

  env = var.env 
}