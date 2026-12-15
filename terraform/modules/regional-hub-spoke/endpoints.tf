locals {
  ssm_services = toset(["ssm", "ssmmessages", "ec2messages"])
}

# Regional SSM Interface Endpoints in Hub VPC (private_dns_enabled = false for custom PHZ)
resource "aws_vpc_endpoint" "ssm" {
  for_each            = local.ssm_services
  vpc_id              = aws_vpc.hub.id
  service_name        = "com.amazonaws.${data.aws_region.current.region}.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.hub_private[*].id
  security_group_ids  = [aws_security_group.ssm_endpoints.id]
  private_dns_enabled = false

  tags = {
    Name = "${var.region_label}-${each.key}-vpce"
  }
}

# Centralized S3 Interface Endpoint (Singapore Hub only)
resource "aws_vpc_endpoint" "s3" {
  count               = var.enable_s3_endpoint ? 1 : 0
  vpc_id              = aws_vpc.hub.id
  service_name        = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.hub_private[*].id
  security_group_ids  = [aws_security_group.s3_endpoint[0].id]
  private_dns_enabled = false

  tags = {
    Name = "${var.region_label}-s3-vpce"
  }
}
