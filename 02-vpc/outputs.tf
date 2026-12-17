output "account_ids" {
  value = {
    hub   = data.aws_caller_identity.hub.account_id
    spoke = data.aws_caller_identity.spoke.account_id
  }
}

output "is_cross_account" {
  value = data.aws_caller_identity.hub.account_id != data.aws_caller_identity.spoke.account_id
}

output "profiles" {
  value = {
    hub   = var.hub_profile
    spoke = var.spoke_profile
  }
}

output "regions" {
  value = {
    singapore = var.singapore_region
    tokyo     = var.tokyo_region
    ireland   = var.ireland_region
  }
}

output "cidrs" {
  value = {
    sg_hub   = var.sg_hub_cidr
    sg_spoke = var.sg_spoke_cidr
    jp_hub   = var.jp_hub_cidr
    jp_spoke = var.jp_spoke_cidr
    ie_hub   = var.ie_hub_cidr
    ie_spoke = var.ie_spoke_cidr
  }
}

output "vpc_ids" {
  value = {
    sg_hub   = aws_vpc.sg_hub.id
    sg_spoke = aws_vpc.sg_spoke.id
    jp_hub   = aws_vpc.jp_hub.id
    jp_spoke = aws_vpc.jp_spoke.id
    ie_hub   = aws_vpc.ie_hub.id
    ie_spoke = aws_vpc.ie_spoke.id
  }
}

output "subnet_ids" {
  value = {
    sg_hub_private   = aws_subnet.sg_hub_private[*].id
    sg_spoke_private = aws_subnet.sg_spoke_private.id
    jp_hub_private   = aws_subnet.jp_hub_private[*].id
    jp_spoke_private = aws_subnet.jp_spoke_private.id
    ie_hub_private   = aws_subnet.ie_hub_private[*].id
    ie_spoke_private = aws_subnet.ie_spoke_private.id
  }
}

output "route_table_ids" {
  value = {
    sg_hub   = aws_route_table.sg_hub.id
    sg_spoke = aws_route_table.sg_spoke.id
    jp_hub   = aws_route_table.jp_hub.id
    jp_spoke = aws_route_table.jp_spoke.id
    ie_hub   = aws_route_table.ie_hub.id
    ie_spoke = aws_route_table.ie_spoke.id
  }
}
