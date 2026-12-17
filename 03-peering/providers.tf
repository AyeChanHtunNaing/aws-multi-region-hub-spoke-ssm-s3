provider "aws" {
  region  = data.terraform_remote_state.vpc.outputs.regions.singapore
  profile = data.terraform_remote_state.vpc.outputs.profiles.hub

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "tokyo"
  region  = data.terraform_remote_state.vpc.outputs.regions.tokyo
  profile = data.terraform_remote_state.vpc.outputs.profiles.hub

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "ireland"
  region  = data.terraform_remote_state.vpc.outputs.regions.ireland
  profile = data.terraform_remote_state.vpc.outputs.profiles.hub

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}

# --- Spoke Account Providers ---
provider "aws" {
  alias   = "spoke_sg"
  region  = data.terraform_remote_state.vpc.outputs.regions.singapore
  profile = data.terraform_remote_state.vpc.outputs.profiles.spoke

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "spoke_tokyo"
  region  = data.terraform_remote_state.vpc.outputs.regions.tokyo
  profile = data.terraform_remote_state.vpc.outputs.profiles.spoke

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "spoke_ireland"
  region  = data.terraform_remote_state.vpc.outputs.regions.ireland
  profile = data.terraform_remote_state.vpc.outputs.profiles.spoke

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "03-peering"
      ManagedBy = "Terraform"
    }
  }
}
