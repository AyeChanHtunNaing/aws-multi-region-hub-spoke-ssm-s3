variable "hub_profile" {
  type        = string
  description = "Optional AWS CLI profile for the Hub account (null uses default credentials)"
  default     = null
}

variable "spoke_profile" {
  type        = string
  description = "Optional AWS CLI profile for the Spoke account (null uses default credentials for same-account mode)"
  default     = null
}

variable "singapore_region" {
  type    = string
  default = "ap-southeast-1"
}

variable "tokyo_region" {
  type    = string
  default = "ap-northeast-1"
}

variable "ireland_region" {
  type    = string
  default = "eu-west-1"
}

variable "sg_hub_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "sg_spoke_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "jp_hub_cidr" {
  type    = string
  default = "172.16.0.0/16"
}

variable "jp_spoke_cidr" {
  type    = string
  default = "172.17.0.0/16"
}

variable "ie_hub_cidr" {
  type    = string
  default = "192.168.0.0/16"
}

variable "ie_spoke_cidr" {
  type    = string
  default = "192.169.0.0/16"
}
