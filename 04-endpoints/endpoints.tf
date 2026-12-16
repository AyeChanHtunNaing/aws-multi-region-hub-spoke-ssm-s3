# Singapore Regional SSM Endpoints
resource "aws_vpc_endpoint" "sg_ssm" {
  for_each            = local.ssm_services
  vpc_id              = local.vpcs.sg_hub
  service_name        = "com.amazonaws.${local.regions.singapore}.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = local.subnets.sg_hub_private
  security_group_ids  = [aws_security_group.sg_ssm_endpoints.id]
  private_dns_enabled = false
  tags                = { Name = "sg-${each.key}-vpce" }
}

# Centralized Singapore S3 Interface Endpoint
resource "aws_vpc_endpoint" "sg_s3" {
  vpc_id              = local.vpcs.sg_hub
  service_name        = "com.amazonaws.${local.regions.singapore}.s3"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = local.subnets.sg_hub_private
  security_group_ids  = [aws_security_group.sg_s3_endpoint.id]
  private_dns_enabled = false
  tags                = { Name = "sg-s3-vpce" }
}

# Tokyo Regional SSM Endpoints
resource "aws_vpc_endpoint" "jp_ssm" {
  provider            = aws.tokyo
  for_each            = local.ssm_services
  vpc_id              = local.vpcs.jp_hub
  service_name        = "com.amazonaws.${local.regions.tokyo}.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = local.subnets.jp_hub_private
  security_group_ids  = [aws_security_group.jp_ssm_endpoints.id]
  private_dns_enabled = false
  tags                = { Name = "jp-${each.key}-vpce" }
}

# Ireland Regional SSM Endpoints
resource "aws_vpc_endpoint" "ie_ssm" {
  provider            = aws.ireland
  for_each            = local.ssm_services
  vpc_id              = local.vpcs.ie_hub
  service_name        = "com.amazonaws.${local.regions.ireland}.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = local.subnets.ie_hub_private
  security_group_ids  = [aws_security_group.ie_ssm_endpoints.id]
  private_dns_enabled = false
  tags                = { Name = "ie-${each.key}-vpce" }
}
