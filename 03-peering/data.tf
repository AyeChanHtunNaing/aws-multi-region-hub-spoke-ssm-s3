data "terraform_remote_state" "vpc" {
  backend = "local"
  config = {
    path = "../02-vpc/terraform.tfstate"
  }
}
