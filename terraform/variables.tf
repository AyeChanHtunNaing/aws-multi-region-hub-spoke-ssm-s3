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

variable "ami_name_tag" {
  type    = string
  default = "ssm-lab-ubuntu-no-ssm-agent"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}
