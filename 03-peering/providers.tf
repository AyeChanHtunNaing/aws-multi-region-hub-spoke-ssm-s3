provider "aws" {
  region = data.terraform_remote_state.vpc.outputs.regions.singapore

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "tokyo"
  region = data.terraform_remote_state.vpc.outputs.regions.tokyo

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "ireland"
  region = data.terraform_remote_state.vpc.outputs.regions.ireland

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}
