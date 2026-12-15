# --- Shared IAM Role & Instance Profile for all Spoke EC2s ---
resource "aws_iam_role" "ssm_ec2" {
  name = "ssm-3region-spoke-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ssm_ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm_ec2" {
  name = "ssm-3region-spoke-ec2-profile"
  role = aws_iam_role.ssm_ec2.name
}

# --- Region 1: Singapore (Regional SSM Hub + Centralized S3 Interface Endpoint) ---
module "singapore" {
  source = "./modules/regional-hub-spoke"

  region_label           = "sg"
  hub_cidr               = var.sg_hub_cidr
  spoke_cidr             = var.sg_spoke_cidr
  enable_s3_endpoint     = true
  extra_s3_allowed_cidrs = [var.jp_spoke_cidr, var.ie_spoke_cidr]
  s3_download_region     = var.singapore_region
  ami_name_tag           = var.ami_name_tag
  instance_type          = var.instance_type
  instance_profile_name  = aws_iam_instance_profile.ssm_ec2.name
}

# --- Region 2: Tokyo (Regional SSM Hub + Spoke) ---
module "tokyo" {
  source = "./modules/regional-hub-spoke"
  providers = {
    aws = aws.tokyo
  }

  region_label          = "jp"
  hub_cidr              = var.jp_hub_cidr
  spoke_cidr            = var.jp_spoke_cidr
  enable_s3_endpoint    = false
  extra_egress_cidrs    = [var.sg_hub_cidr]
  s3_download_region    = var.singapore_region
  ami_name_tag          = var.ami_name_tag
  instance_type         = var.instance_type
  instance_profile_name = aws_iam_instance_profile.ssm_ec2.name
}

# --- Region 3: Ireland (Regional SSM Hub + Spoke) ---
module "ireland" {
  source = "./modules/regional-hub-spoke"
  providers = {
    aws = aws.ireland
  }

  region_label          = "ie"
  hub_cidr              = var.ie_hub_cidr
  spoke_cidr            = var.ie_spoke_cidr
  enable_s3_endpoint    = false
  extra_egress_cidrs    = [var.sg_hub_cidr]
  s3_download_region    = var.singapore_region
  ami_name_tag          = var.ami_name_tag
  instance_type         = var.instance_type
  instance_profile_name = aws_iam_instance_profile.ssm_ec2.name
}

# --- Cross-Region VPC Peering: Tokyo Spoke <-> Singapore Hub (S3 Access) ---
resource "aws_vpc_peering_connection" "tokyo_to_sg_hub" {
  provider    = aws.tokyo
  vpc_id      = module.tokyo.spoke_vpc_id
  peer_vpc_id = module.singapore.hub_vpc_id
  peer_region = var.singapore_region
  auto_accept = false

  tags = {
    Name = "jp-spoke-to-sg-hub"
  }
}

resource "aws_vpc_peering_connection_accepter" "tokyo_to_sg_hub" {
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_to_sg_hub.id
  auto_accept               = true

  tags = {
    Name = "jp-spoke-to-sg-hub-accepter"
  }
}

resource "aws_route" "tokyo_spoke_to_sg_hub" {
  provider                  = aws.tokyo
  route_table_id            = module.tokyo.spoke_route_table_id
  destination_cidr_block    = var.sg_hub_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_to_sg_hub.id
  depends_on                = [aws_vpc_peering_connection_accepter.tokyo_to_sg_hub]
}

resource "aws_route" "sg_hub_to_tokyo_spoke" {
  route_table_id            = module.singapore.hub_route_table_id
  destination_cidr_block    = var.jp_spoke_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_to_sg_hub.id
  depends_on                = [aws_vpc_peering_connection_accepter.tokyo_to_sg_hub]
}

# --- Cross-Region VPC Peering: Ireland Spoke <-> Singapore Hub (S3 Access) ---
resource "aws_vpc_peering_connection" "ireland_to_sg_hub" {
  provider    = aws.ireland
  vpc_id      = module.ireland.spoke_vpc_id
  peer_vpc_id = module.singapore.hub_vpc_id
  peer_region = var.singapore_region
  auto_accept = false

  tags = {
    Name = "ie-spoke-to-sg-hub"
  }
}

resource "aws_vpc_peering_connection_accepter" "ireland_to_sg_hub" {
  vpc_peering_connection_id = aws_vpc_peering_connection.ireland_to_sg_hub.id
  auto_accept               = true

  tags = {
    Name = "ie-spoke-to-sg-hub-accepter"
  }
}

resource "aws_route" "ireland_spoke_to_sg_hub" {
  provider                  = aws.ireland
  route_table_id            = module.ireland.spoke_route_table_id
  destination_cidr_block    = var.sg_hub_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.ireland_to_sg_hub.id
  depends_on                = [aws_vpc_peering_connection_accepter.ireland_to_sg_hub]
}

resource "aws_route" "sg_hub_to_ireland_spoke" {
  route_table_id            = module.singapore.hub_route_table_id
  destination_cidr_block    = var.ie_spoke_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.ireland_to_sg_hub.id
  depends_on                = [aws_vpc_peering_connection_accepter.ireland_to_sg_hub]
}

# --- Cross-Region Route 53 PHZ Associations for Singapore S3 ---
resource "aws_route53_zone_association" "tokyo_spoke_s3_phz" {
  zone_id    = module.singapore.s3_phz_id
  vpc_id     = module.tokyo.spoke_vpc_id
  vpc_region = var.tokyo_region
}

resource "aws_route53_zone_association" "ireland_spoke_s3_phz" {
  zone_id    = module.singapore.s3_phz_id
  vpc_id     = module.ireland.spoke_vpc_id
  vpc_region = var.ireland_region
}
