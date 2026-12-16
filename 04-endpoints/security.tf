# Singapore SSM Endpoint SG
resource "aws_security_group" "sg_ssm_endpoints" {
  name        = "singapore-ssm-endpoints-sg"
  description = "Allow HTTPS from Singapore Spoke to SG SSM endpoints"
  vpc_id      = local.vpcs.sg_hub

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [local.cidrs.sg_spoke]
  }

  tags = { Name = "sg-ssm-endpoints-sg" }
}

# Centralized Singapore S3 Endpoint SG (allows SG, Tokyo, and Ireland Spokes)
resource "aws_security_group" "sg_s3_endpoint" {
  name        = "singapore-s3-endpoint-sg"
  description = "Allow HTTPS from SG, Tokyo, and Ireland Spokes to centralized S3 endpoint"
  vpc_id      = local.vpcs.sg_hub

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [local.cidrs.sg_spoke, local.cidrs.jp_spoke, local.cidrs.ie_spoke]
  }

  tags = { Name = "sg-s3-endpoint-sg" }
}

# Tokyo SSM Endpoint SG
resource "aws_security_group" "jp_ssm_endpoints" {
  provider    = aws.tokyo
  name        = "jp-ssm-endpoints-sg"
  description = "Allow HTTPS from Tokyo Spoke to JP SSM endpoints"
  vpc_id      = local.vpcs.jp_hub

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [local.cidrs.jp_spoke]
  }

  tags = { Name = "jp-ssm-endpoints-sg" }
}

# Ireland SSM Endpoint SG
resource "aws_security_group" "ie_ssm_endpoints" {
  provider    = aws.ireland
  name        = "ie-ssm-endpoints-sg"
  description = "Allow HTTPS from Ireland Spoke to IE SSM endpoints"
  vpc_id      = local.vpcs.ie_hub

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [local.cidrs.ie_spoke]
  }

  tags = { Name = "ie-ssm-endpoints-sg" }
}
