# --- Spoke Security Groups (No inbound; HTTPS 443 egress only to Hubs) ---
resource "aws_security_group" "sg_spoke_ec2" {
  provider    = aws.spoke_sg
  name        = "singapore-spoke-ec2-sg"
  description = "HTTPS egress only to Singapore Hub"
  vpc_id      = local.vpcs.sg_spoke

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [local.cidrs.sg_hub]
  }

  tags = { Name = "sg-spoke-ec2-sg" }
}

resource "aws_security_group" "jp_spoke_ec2" {
  provider    = aws.spoke_tokyo
  name        = "jp-spoke-ec2-sg"
  description = "HTTPS egress only to Tokyo Hub and Singapore Hub (S3)"
  vpc_id      = local.vpcs.jp_spoke

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [local.cidrs.jp_hub, local.cidrs.sg_hub]
  }

  tags = { Name = "jp-spoke-ec2-sg" }
}

resource "aws_security_group" "ie_spoke_ec2" {
  provider    = aws.spoke_ireland
  name        = "ie-spoke-ec2-sg"
  description = "HTTPS egress only to Ireland Hub and Singapore Hub (S3)"
  vpc_id      = local.vpcs.ie_spoke

  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [local.cidrs.ie_hub, local.cidrs.sg_hub]
  }

  tags = { Name = "ie-spoke-ec2-sg" }
}

# --- Spoke EC2 Instances ---
resource "aws_instance" "sg_spoke" {
  provider                    = aws.spoke_sg
  ami                         = data.aws_ami.sg_ubuntu_no_ssm.id
  instance_type               = var.instance_type
  subnet_id                   = local.subnets.sg_spoke_private
  vpc_security_group_ids      = [aws_security_group.sg_spoke_ec2.id]
  iam_instance_profile        = aws_iam_instance_profile.ssm_ec2.name
  associate_public_ip_address = false
  user_data                   = local.ssm_install_user_data
  depends_on                  = [aws_iam_role_policy_attachment.ssm_core, aws_ami_launch_permission.sg_ubuntu_no_ssm]

  tags = { Name = "sg-spoke-ec2" }
}

resource "aws_instance" "jp_spoke" {
  provider                    = aws.spoke_tokyo
  ami                         = data.aws_ami.jp_ubuntu_no_ssm.id
  instance_type               = var.instance_type
  subnet_id                   = local.subnets.jp_spoke_private
  vpc_security_group_ids      = [aws_security_group.jp_spoke_ec2.id]
  iam_instance_profile        = aws_iam_instance_profile.ssm_ec2.name
  associate_public_ip_address = false
  user_data                   = local.ssm_install_user_data
  depends_on                  = [aws_iam_role_policy_attachment.ssm_core, aws_ami_launch_permission.jp_ubuntu_no_ssm]

  tags = { Name = "jp-spoke-ec2" }
}

resource "aws_instance" "ie_spoke" {
  provider                    = aws.spoke_ireland
  ami                         = data.aws_ami.ie_ubuntu_no_ssm.id
  instance_type               = var.instance_type
  subnet_id                   = local.subnets.ie_spoke_private
  vpc_security_group_ids      = [aws_security_group.ie_spoke_ec2.id]
  iam_instance_profile        = aws_iam_instance_profile.ssm_ec2.name
  associate_public_ip_address = false
  user_data                   = local.ssm_install_user_data
  depends_on                  = [aws_iam_role_policy_attachment.ssm_core, aws_ami_launch_permission.ie_ubuntu_no_ssm]

  tags = { Name = "ie-spoke-ec2" }
}
