provider "aws" {
  region  = var.singapore_region
  profile = var.hub_profile

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "02-vpc"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "tokyo"
  region  = var.tokyo_region
  profile = var.hub_profile

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "02-vpc"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "ireland"
  region  = var.ireland_region
  profile = var.hub_profile

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "02-vpc"
      ManagedBy = "Terraform"
    }
  }
}

# --- Spoke Account Providers ---
provider "aws" {
  alias   = "spoke_sg"
  region  = var.singapore_region
  profile = var.spoke_profile

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "02-vpc"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "spoke_tokyo"
  region  = var.tokyo_region
  profile = var.spoke_profile

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "02-vpc"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias   = "spoke_ireland"
  region  = var.ireland_region
  profile = var.spoke_profile

  default_tags {
    tags = {
      Project   = "ssm-3region-hub-spoke"
      Stage     = "02-vpc"
      ManagedBy = "Terraform"
    }
  }
}
