data "aws_ami" "ubuntu_no_ssm" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "tag:Name"
    values = [var.ami_name_tag]
  }
}

resource "aws_instance" "spoke" {
  ami                         = data.aws_ami.ubuntu_no_ssm.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.spoke_private.id
  vpc_security_group_ids      = [aws_security_group.spoke_ec2.id]
  iam_instance_profile        = var.instance_profile_name
  associate_public_ip_address = false

  user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail
    exec > /var/log/ssm-bootstrap.log 2>&1

    URL="https://s3.${var.s3_download_region}.amazonaws.com/amazon-ssm-${var.s3_download_region}/latest/debian_amd64/amazon-ssm-agent.deb"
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

  tags = {
    Name = "${var.region_label}-spoke-ec2"
  }
}
