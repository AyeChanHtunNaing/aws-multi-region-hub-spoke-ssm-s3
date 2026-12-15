variable "region_label" {
  type        = string
  description = "Short label for naming resources (e.g., sg, jp, ie)"
}

variable "hub_cidr" {
  type        = string
  description = "CIDR block for the regional Hub VPC"
}

variable "spoke_cidr" {
  type        = string
  description = "CIDR block for the regional Spoke VPC"
}

variable "enable_s3_endpoint" {
  type        = bool
  description = "Whether this region's Hub hosts the centralized S3 Interface Endpoint"
  default     = false
}

variable "extra_s3_allowed_cidrs" {
  type        = list(string)
  description = "Additional Spoke CIDRs from remote regions allowed to access the centralized S3 endpoint"
  default     = []
}

variable "extra_egress_cidrs" {
  type        = list(string)
  description = "Additional Hub CIDRs (e.g., Singapore Hub) that the Spoke EC2 needs HTTPS egress to"
  default     = []
}

variable "s3_download_region" {
  type        = string
  description = "Region hosting the centralized S3 Interface Endpoint for SSM Agent download"
  default     = "ap-southeast-1"
}

variable "ami_name_tag" {
  type        = string
  description = "Name tag of the Packer-built Ubuntu AMI without SSM Agent"
  default     = "ssm-lab-ubuntu-no-ssm-agent"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for Spoke private instance"
  default     = "t3.micro"
}

variable "instance_profile_name" {
  type        = string
  description = "IAM instance profile name with AmazonSSMManagedInstanceCore"
}
