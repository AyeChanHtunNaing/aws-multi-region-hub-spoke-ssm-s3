# --- SSM Private Hosted Zones (ssm, ssmmessages, ec2messages) ---
resource "aws_route53_zone" "ssm" {
  for_each = local.ssm_services
  name     = "${each.key}.${data.aws_region.current.region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.hub.id
  }

  tags = {
    Name = "${var.region_label}-${each.key}-phz"
  }
}

resource "aws_route53_zone_association" "ssm_spoke" {
  for_each = local.ssm_services
  zone_id  = aws_route53_zone.ssm[each.key].zone_id
  vpc_id   = aws_vpc.spoke.id
}

resource "aws_route53_record" "ssm_alias" {
  for_each = local.ssm_services
  zone_id  = aws_route53_zone.ssm[each.key].zone_id
  name     = "${each.key}.${data.aws_region.current.region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.ssm[each.key].dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.ssm[each.key].dns_entry[0].hosted_zone_id
    evaluate_target_health = true
  }
}

# --- Centralized S3 Private Hosted Zone (Singapore Hub only) ---
resource "aws_route53_zone" "s3" {
  count = var.enable_s3_endpoint ? 1 : 0
  name  = "s3.${data.aws_region.current.region}.amazonaws.com"

  vpc {
    vpc_id = aws_vpc.hub.id
  }

  tags = {
    Name = "${var.region_label}-s3-phz"
  }
}

resource "aws_route53_zone_association" "s3_spoke" {
  count   = var.enable_s3_endpoint ? 1 : 0
  zone_id = aws_route53_zone.s3[0].zone_id
  vpc_id  = aws_vpc.spoke.id
}

locals {
  # Strip leading "*." from S3 Interface Endpoint DNS name for valid Route 53 Alias target
  s3_endpoint_dns = var.enable_s3_endpoint ? replace(aws_vpc_endpoint.s3[0].dns_entry[0].dns_name, "*.", "") : null
}

resource "aws_route53_record" "s3_apex" {
  count   = var.enable_s3_endpoint ? 1 : 0
  zone_id = aws_route53_zone.s3[0].zone_id
  name    = "s3.${data.aws_region.current.region}.amazonaws.com"
  type    = "A"

  alias {
    name                   = local.s3_endpoint_dns
    zone_id                = aws_vpc_endpoint.s3[0].dns_entry[0].hosted_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "s3_wildcard" {
  count   = var.enable_s3_endpoint ? 1 : 0
  zone_id = aws_route53_zone.s3[0].zone_id
  name    = "*.s3.${data.aws_region.current.region}.amazonaws.com"
  type    = "A"

  alias {
    name                   = local.s3_endpoint_dns
    zone_id                = aws_vpc_endpoint.s3[0].dns_entry[0].hosted_zone_id
    evaluate_target_health = true
  }
}
