locals {
  name = "${var.project}-${var.environment}"
}

module "network" {
  source      = "./modules/network"
  name        = local.name
  vpc_cidr    = var.vpc_cidr
  subnet_cidr = var.subnet_cidr
  admin_cidr  = var.admin_cidr
}

data "aws_caller_identity" "current" {}

module "backup_bucket" {
  source      = "./modules/backup_bucket"
  bucket_name = "${local.name}-backup-${data.aws_caller_identity.current.account_id}"
}

module "compute" {
  source            = "./modules/compute"
  name              = local.name
  subnet_id         = module.network.subnet_id
  security_group_id = module.network.security_group_id
  instance_type     = var.instance_type
  public_key_path   = var.public_key_path
  bucket_arn        = module.backup_bucket.bucket_arn
}
