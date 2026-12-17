data "terraform_remote_state" "vpc" {
  backend = "local"
  config = {
    path = "../02-vpc/terraform.tfstate"
  }
}

locals {
  vpcs             = data.terraform_remote_state.vpc.outputs.vpc_ids
  subnets          = data.terraform_remote_state.vpc.outputs.subnet_ids
  cidrs            = data.terraform_remote_state.vpc.outputs.cidrs
  regions          = data.terraform_remote_state.vpc.outputs.regions
  profiles         = data.terraform_remote_state.vpc.outputs.profiles
  account_ids      = data.terraform_remote_state.vpc.outputs.account_ids
  is_cross_account = data.terraform_remote_state.vpc.outputs.is_cross_account

  ssm_install_user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail
    exec > /var/log/ssm-install.log 2>&1

    URL="https://s3.${local.regions.singapore}.amazonaws.com/amazon-ssm-${local.regions.singapore}/latest/debian_amd64/amazon-ssm-agent.deb"
    echo "Downloading SSM Agent from $URL"

    for i in $(seq 1 30); do
      if curl -fsSL --connect-timeout 5 "$URL" -o /tmp/amazon-ssm-agent.deb; then
        echo "Downloaded successfully on attempt $i"
        break
      fi
      echo "Attempt $i failed; retrying in 10s..."
      sleep 10
    done

    dpkg -i /tmp/amazon-ssm-agent.deb
    systemctl enable --now amazon-ssm-agent
    echo "SSM Agent installed and started"
  EOF
}

data "aws_ami" "sg_ubuntu_no_ssm" {
  most_recent = true
  owners      = ["self"]
  filter {
    name   = "tag:Name"
    values = [var.ami_name_tag]
  }
}

data "aws_ami" "jp_ubuntu_no_ssm" {
  provider    = aws.tokyo
  most_recent = true
  owners      = ["self"]
  filter {
    name   = "tag:Name"
    values = [var.ami_name_tag]
  }
}

data "aws_ami" "ie_ubuntu_no_ssm" {
  provider    = aws.ireland
  most_recent = true
  owners      = ["self"]
  filter {
    name   = "tag:Name"
    values = [var.ami_name_tag]
  }
}

# Share Hub AMIs with the Spoke account automatically in cross-account mode
resource "aws_ami_launch_permission" "sg_ubuntu_no_ssm" {
  count      = local.is_cross_account ? 1 : 0
  image_id   = data.aws_ami.sg_ubuntu_no_ssm.id
  account_id = local.account_ids.spoke
}

resource "aws_ami_launch_permission" "jp_ubuntu_no_ssm" {
  provider   = aws.tokyo
  count      = local.is_cross_account ? 1 : 0
  image_id   = data.aws_ami.jp_ubuntu_no_ssm.id
  account_id = local.account_ids.spoke
}

resource "aws_ami_launch_permission" "ie_ubuntu_no_ssm" {
  provider   = aws.ireland
  count      = local.is_cross_account ? 1 : 0
  image_id   = data.aws_ami.ie_ubuntu_no_ssm.id
  account_id = local.account_ids.spoke
}
