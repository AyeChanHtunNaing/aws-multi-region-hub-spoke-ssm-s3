# Default provider: Singapore (central S3 Hub + SG SSM Hub & Spoke)
provider "aws" {
  region = var.singapore_region

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "tokyo"
  region = var.tokyo_region

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "ireland"
  region = var.ireland_region

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      ManagedBy = "Terraform"
    }
  }
}
