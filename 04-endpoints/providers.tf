provider "aws" {
  region = local.regions.singapore

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "tokyo"
  region = local.regions.tokyo

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "ireland"
  region = local.regions.ireland

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "04-endpoints"
      ManagedBy = "Terraform"
    }
  }
}
