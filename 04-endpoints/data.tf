data "terraform_remote_state" "vpc" {
  backend = "local"
  config = {
    path = "../02-vpc/terraform.tfstate"
  }
}

locals {
  vpcs         = data.terraform_remote_state.vpc.outputs.vpc_ids
  subnets      = data.terraform_remote_state.vpc.outputs.subnet_ids
  cidrs        = data.terraform_remote_state.vpc.outputs.cidrs
  regions      = data.terraform_remote_state.vpc.outputs.regions
  ssm_services = toset(["ssm", "ssmmessages", "ec2messages"])
}
