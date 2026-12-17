provider "aws" {
  region  = local.regions.singapore
  profile = local.profiles.hub

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "tokyo"
  region  = local.regions.tokyo
  profile = local.profiles.hub

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "ireland"
  region  = local.regions.ireland
  profile = local.profiles.hub

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}

# --- Spoke Account Providers (used for cross-account Route 53 PHZ associations) ---
provider "aws" {
  alias   = "spoke_sg"
  region  = local.regions.singapore
  profile = local.profiles.spoke

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "spoke_tokyo"
  region  = local.regions.tokyo
  profile = local.profiles.spoke

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "spoke_ireland"
  region  = local.regions.ireland
  profile = local.profiles.spoke

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}
