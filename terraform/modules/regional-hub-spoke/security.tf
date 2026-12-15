# Security Group for regional SSM Interface Endpoints (ssm, ssmmessages, ec2messages)
resource "aws_security_group" "ssm_endpoints" {
  name        = "${var.region_label}-ssm-endpoints-sg"
  description = "Allow HTTPS from regional Spoke VPC to SSM Interface Endpoints"
  vpc_id      = aws_vpc.hub.id

  ingress {
    description = "HTTPS from regional Spoke"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.spoke_cidr]
  }

  tags = {
    Name = "${var.region_label}-ssm-endpoints-sg"
  }
}

# Security Group for centralized S3 Interface Endpoint (Singapore Hub only)
resource "aws_security_group" "s3_endpoint" {
  count       = var.enable_s3_endpoint ? 1 : 0
  name        = "${var.region_label}-s3-endpoint-sg"
  description = "Allow HTTPS from local and remote Spoke VPCs to S3 Interface Endpoint"
  vpc_id      = aws_vpc.hub.id

  ingress {
    description = "HTTPS from authorized Spoke CIDRs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = concat([var.spoke_cidr], var.extra_s3_allowed_cidrs)
  }

  tags = {
    Name = "${var.region_label}-s3-endpoint-sg"
  }
}

# Security Group for Spoke Private EC2 (no inbound rules; HTTPS egress only to Hubs)
resource "aws_security_group" "spoke_ec2" {
  name        = "${var.region_label}-spoke-ec2-sg"
  description = "Private EC2 with no inbound access and HTTPS-only egress to Hub endpoints"
  vpc_id      = aws_vpc.spoke.id

  egress {
    description = "HTTPS to regional Hub and central S3 Hub"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = distinct(concat([var.hub_cidr], var.extra_egress_cidrs))
  }

  tags = {
    Name = "${var.region_label}-spoke-ec2-sg"
  }
}
