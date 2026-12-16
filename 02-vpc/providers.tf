provider "aws" {
  region = var.singapore_region

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "02-vpc"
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
      Stage     = "02-vpc"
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
      Stage     = "02-vpc"
      ManagedBy = "Terraform"
    }
  }
}
