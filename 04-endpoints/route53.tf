# --- Singapore SSM PHZs ---
resource "aws_route53_zone" "sg_ssm" {
  for_each = local.ssm_services
  name     = "${each.key}.${local.regions.singapore}.amazonaws.com"
  vpc { vpc_id = local.vpcs.sg_hub }
  tags = { Name = "sg-${each.key}-phz" }
}

resource "aws_route53_vpc_association_authorization" "sg_ssm_spoke" {
  for_each = local.is_cross_account ? local.ssm_services : toset([])
  zone_id  = aws_route53_zone.sg_ssm[each.key].zone_id
  vpc_id   = local.vpcs.sg_spoke
}

resource "aws_route53_zone_association" "sg_ssm_spoke" {
  provider   = aws.spoke_sg
  for_each   = local.ssm_services
  zone_id    = aws_route53_zone.sg_ssm[each.key].zone_id
  vpc_id     = local.vpcs.sg_spoke
  depends_on = [aws_route53_vpc_association_authorization.sg_ssm_spoke]
}

resource "aws_route53_record" "sg_ssm_alias" {
  for_each = local.ssm_services
  zone_id  = aws_route53_zone.sg_ssm[each.key].zone_id
  name     = "${each.key}.${local.regions.singapore}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.sg_ssm[each.key].dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.sg_ssm[each.key].dns_entry[0].hosted_zone_id
    evaluate_target_health = true
  }
}

# --- Centralized Singapore S3 PHZ (associated with SG, Tokyo, Ireland Spokes) ---
resource "aws_route53_zone" "sg_s3" {
  name = "s3.${local.regions.singapore}.amazonaws.com"
  vpc { vpc_id = local.vpcs.sg_hub }
  tags = { Name = "sg-s3-phz" }
}

resource "aws_route53_vpc_association_authorization" "sg_s3_sg_spoke" {
  count   = local.is_cross_account ? 1 : 0
  zone_id = aws_route53_zone.sg_s3.zone_id
  vpc_id  = local.vpcs.sg_spoke
}

resource "aws_route53_zone_association" "sg_s3_sg_spoke" {
  provider   = aws.spoke_sg
  zone_id    = aws_route53_zone.sg_s3.zone_id
  vpc_id     = local.vpcs.sg_spoke
  depends_on = [aws_route53_vpc_association_authorization.sg_s3_sg_spoke]
}

resource "aws_route53_vpc_association_authorization" "sg_s3_jp_spoke" {
  count      = local.is_cross_account ? 1 : 0
  zone_id    = aws_route53_zone.sg_s3.zone_id
  vpc_id     = local.vpcs.jp_spoke
  vpc_region = local.regions.tokyo
}

resource "aws_route53_zone_association" "sg_s3_jp_spoke" {
  provider   = aws.spoke_tokyo
  zone_id    = aws_route53_zone.sg_s3.zone_id
  vpc_id     = local.vpcs.jp_spoke
  vpc_region = local.regions.tokyo
  depends_on = [aws_route53_vpc_association_authorization.sg_s3_jp_spoke]
}

resource "aws_route53_vpc_association_authorization" "sg_s3_ie_spoke" {
  count      = local.is_cross_account ? 1 : 0
  zone_id    = aws_route53_zone.sg_s3.zone_id
  vpc_id     = local.vpcs.ie_spoke
  vpc_region = local.regions.ireland
}

resource "aws_route53_zone_association" "sg_s3_ie_spoke" {
  provider   = aws.spoke_ireland
  zone_id    = aws_route53_zone.sg_s3.zone_id
  vpc_id     = local.vpcs.ie_spoke
  vpc_region = local.regions.ireland
  depends_on = [aws_route53_vpc_association_authorization.sg_s3_ie_spoke]
}

locals {
  sg_s3_endpoint_dns = replace(aws_vpc_endpoint.sg_s3.dns_entry[0].dns_name, "*.", "")
}

resource "aws_route53_record" "sg_s3_apex" {
  zone_id = aws_route53_zone.sg_s3.zone_id
  name    = "s3.${local.regions.singapore}.amazonaws.com"
  type    = "A"

  alias {
    name                   = local.sg_s3_endpoint_dns
    zone_id                = aws_vpc_endpoint.sg_s3.dns_entry[0].hosted_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "sg_s3_wildcard" {
  zone_id = aws_route53_zone.sg_s3.zone_id
  name    = "*.s3.${local.regions.singapore}.amazonaws.com"
  type    = "A"

  alias {
    name                   = local.sg_s3_endpoint_dns
    zone_id                = aws_vpc_endpoint.sg_s3.dns_entry[0].hosted_zone_id
    evaluate_target_health = true
  }
}

# --- Tokyo SSM PHZs ---
resource "aws_route53_zone" "jp_ssm" {
  provider = aws.tokyo
  for_each = local.ssm_services
  name     = "${each.key}.${local.regions.tokyo}.amazonaws.com"
  vpc { vpc_id = local.vpcs.jp_hub }
  tags = { Name = "jp-${each.key}-phz" }
}

resource "aws_route53_vpc_association_authorization" "jp_ssm_spoke" {
  provider = aws.tokyo
  for_each = local.is_cross_account ? local.ssm_services : toset([])
  zone_id  = aws_route53_zone.jp_ssm[each.key].zone_id
  vpc_id   = local.vpcs.jp_spoke
}

resource "aws_route53_zone_association" "jp_ssm_spoke" {
  provider   = aws.spoke_tokyo
  for_each   = local.ssm_services
  zone_id    = aws_route53_zone.jp_ssm[each.key].zone_id
  vpc_id     = local.vpcs.jp_spoke
  depends_on = [aws_route53_vpc_association_authorization.jp_ssm_spoke]
}

resource "aws_route53_record" "jp_ssm_alias" {
  provider = aws.tokyo
  for_each = local.ssm_services
  zone_id  = aws_route53_zone.jp_ssm[each.key].zone_id
  name     = "${each.key}.${local.regions.tokyo}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.jp_ssm[each.key].dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.jp_ssm[each.key].dns_entry[0].hosted_zone_id
    evaluate_target_health = true
  }
}

# --- Ireland SSM PHZs ---
resource "aws_route53_zone" "ie_ssm" {
  provider = aws.ireland
  for_each = local.ssm_services
  name     = "${each.key}.${local.regions.ireland}.amazonaws.com"
  vpc { vpc_id = local.vpcs.ie_hub }
  tags = { Name = "ie-${each.key}-phz" }
}

resource "aws_route53_vpc_association_authorization" "ie_ssm_spoke" {
  provider = aws.ireland
  for_each = local.is_cross_account ? local.ssm_services : toset([])
  zone_id  = aws_route53_zone.ie_ssm[each.key].zone_id
  vpc_id   = local.vpcs.ie_spoke
}

resource "aws_route53_zone_association" "ie_ssm_spoke" {
  provider   = aws.spoke_ireland
  for_each   = local.ssm_services
  zone_id    = aws_route53_zone.ie_ssm[each.key].zone_id
  vpc_id     = local.vpcs.ie_spoke
  depends_on = [aws_route53_vpc_association_authorization.ie_ssm_spoke]
}

resource "aws_route53_record" "ie_ssm_alias" {
  provider = aws.ireland
  for_each = local.ssm_services
  zone_id  = aws_route53_zone.ie_ssm[each.key].zone_id
  name     = "${each.key}.${local.regions.ireland}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.ie_ssm[each.key].dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.ie_ssm[each.key].dns_entry[0].hosted_zone_id
    evaluate_target_health = true
  }
}
