packer {
  required_plugins {
    amazon = {
      version = ">= 1.3.0"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

source "amazon-ebs" "ubuntu_no_ssm" {
  ami_name                                  = "${var.owner}-ubuntu-no-ssm-agent-{{timestamp}}"
  region                                    = var.build_region
  ami_regions                               = var.target_regions
  ami_users                                 = var.ami_users
  instance_type                             = var.instance_type
  associate_public_ip_address               = true
  temporary_security_group_source_public_ip = true

  vpc_filter {
    filters = {
      "is-default" = "true"
    }
  }

  subnet_filter {
    filters = {
      "default-for-az" = "true"
    }
    most_free = true
  }

  tags = {
    Name = "${var.owner}-ubuntu-no-ssm-agent"
  }

  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
    }
    owners      = ["099720109477"] # Canonical
    most_recent = true
  }

  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = [
    "source.amazon-ebs.ubuntu_no_ssm"
  ]

  provisioner "shell" {
    inline = [
      "echo 'Waiting for snapd seeding to complete...'",
      "sudo snap wait system seed.loaded",
      "echo 'Removing pre-installed amazon-ssm-agent snap...'",
      "sudo snap remove --purge amazon-ssm-agent",
      "if snap list amazon-ssm-agent 2>/dev/null; then echo 'ERROR: amazon-ssm-agent is still installed'; exit 1; fi",
      "which curl >/dev/null 2>&1 || (sudo apt-get update && sudo apt-get install -y curl)",
      "echo 'SUCCESS: amazon-ssm-agent removed and curl verified'"
    ]
  }

  post-processor "manifest" {
    output = "manifest.json"
  }
}
