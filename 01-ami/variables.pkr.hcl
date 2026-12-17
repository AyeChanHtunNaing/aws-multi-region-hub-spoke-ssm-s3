variable "owner" {
  type        = string
  description = "Owner prefix for AMI name and Name tag"
  default     = "ssm-lab"
}

variable "build_region" {
  type        = string
  description = "Primary region where Packer builds the AMI"
  default     = "ap-southeast-1"
}

variable "target_regions" {
  type        = list(string)
  description = "Regions to copy the built AMI to (includes build_region)"
  default     = ["ap-southeast-1", "ap-northeast-1", "eu-west-1"]
}

variable "instance_type" {
  type        = string
  description = "Temporary EC2 instance type used by Packer"
  default     = "t3.micro"
}

variable "ami_users" {
  type        = list(string)
  description = "Optional AWS account IDs granted launch permission on the built AMIs (for cross-account Spoke deployments)"
  default     = []
}
