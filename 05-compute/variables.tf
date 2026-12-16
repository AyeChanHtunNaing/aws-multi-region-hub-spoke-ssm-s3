variable "ami_name_tag" {
  type    = string
  default = "ssm-lab-ubuntu-no-ssm-agent"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}
