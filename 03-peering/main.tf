locals {
  vpcs        = data.terraform_remote_state.vpc.outputs.vpc_ids
  cidrs       = data.terraform_remote_state.vpc.outputs.cidrs
  rts         = data.terraform_remote_state.vpc.outputs.route_table_ids
  regions     = data.terraform_remote_state.vpc.outputs.regions
  account_ids = data.terraform_remote_state.vpc.outputs.account_ids
}

# ==========================================================
# SAME-REGION PEERING (3 Connections: Spoke <-> Regional Hub)
# ==========================================================

# 1. Singapore Spoke <-> Singapore Hub
resource "aws_vpc_peering_connection" "sg" {
  provider      = aws.spoke_sg
  vpc_id        = local.vpcs.sg_spoke
  peer_vpc_id   = local.vpcs.sg_hub
  peer_owner_id = local.account_ids.hub
  auto_accept   = false
  tags          = { Name = "sg-spoke-to-hub" }
}

resource "aws_vpc_peering_connection_accepter" "sg" {
  vpc_peering_connection_id = aws_vpc_peering_connection.sg.id
  auto_accept               = true
  tags                      = { Name = "sg-spoke-to-hub-accepter" }
}

resource "aws_route" "sg_spoke_to_hub" {
  provider                  = aws.spoke_sg
  route_table_id            = local.rts.sg_spoke
  destination_cidr_block    = local.cidrs.sg_hub
  vpc_peering_connection_id = aws_vpc_peering_connection.sg.id
  depends_on                = [aws_vpc_peering_connection_accepter.sg]
}

resource "aws_route" "sg_hub_to_spoke" {
  route_table_id            = local.rts.sg_hub
  destination_cidr_block    = local.cidrs.sg_spoke
  vpc_peering_connection_id = aws_vpc_peering_connection.sg.id
  depends_on                = [aws_vpc_peering_connection_accepter.sg]
}

# 2. Tokyo Spoke <-> Tokyo Hub
resource "aws_vpc_peering_connection" "jp" {
  provider      = aws.spoke_tokyo
  vpc_id        = local.vpcs.jp_spoke
  peer_vpc_id   = local.vpcs.jp_hub
  peer_owner_id = local.account_ids.hub
  auto_accept   = false
  tags          = { Name = "jp-spoke-to-hub" }
}

resource "aws_vpc_peering_connection_accepter" "jp" {
  provider                  = aws.tokyo
  vpc_peering_connection_id = aws_vpc_peering_connection.jp.id
  auto_accept               = true
  tags                      = { Name = "jp-spoke-to-hub-accepter" }
}

resource "aws_route" "jp_spoke_to_hub" {
  provider                  = aws.spoke_tokyo
  route_table_id            = local.rts.jp_spoke
  destination_cidr_block    = local.cidrs.jp_hub
  vpc_peering_connection_id = aws_vpc_peering_connection.jp.id
  depends_on                = [aws_vpc_peering_connection_accepter.jp]
}

resource "aws_route" "jp_hub_to_spoke" {
  provider                  = aws.tokyo
  route_table_id            = local.rts.jp_hub
  destination_cidr_block    = local.cidrs.jp_spoke
  vpc_peering_connection_id = aws_vpc_peering_connection.jp.id
  depends_on                = [aws_vpc_peering_connection_accepter.jp]
}

# 3. Ireland Spoke <-> Ireland Hub
resource "aws_vpc_peering_connection" "ie" {
  provider      = aws.spoke_ireland
  vpc_id        = local.vpcs.ie_spoke
  peer_vpc_id   = local.vpcs.ie_hub
  peer_owner_id = local.account_ids.hub
  auto_accept   = false
  tags          = { Name = "ie-spoke-to-hub" }
}

resource "aws_vpc_peering_connection_accepter" "ie" {
  provider                  = aws.ireland
  vpc_peering_connection_id = aws_vpc_peering_connection.ie.id
  auto_accept               = true
  tags                      = { Name = "ie-spoke-to-hub-accepter" }
}

resource "aws_route" "ie_spoke_to_hub" {
  provider                  = aws.spoke_ireland
  route_table_id            = local.rts.ie_spoke
  destination_cidr_block    = local.cidrs.ie_hub
  vpc_peering_connection_id = aws_vpc_peering_connection.ie.id
  depends_on                = [aws_vpc_peering_connection_accepter.ie]
}

resource "aws_route" "ie_hub_to_spoke" {
  provider                  = aws.ireland
  route_table_id            = local.rts.ie_hub
  destination_cidr_block    = local.cidrs.ie_spoke
  vpc_peering_connection_id = aws_vpc_peering_connection.ie.id
  depends_on                = [aws_vpc_peering_connection_accepter.ie]
}

# ==========================================================
# CROSS-REGION PEERING (Tokyo & Ireland Spokes <-> SG Hub S3)
# ==========================================================

# 4. Tokyo Spoke <-> Singapore Hub
resource "aws_vpc_peering_connection" "jp_to_sg_hub" {
  provider      = aws.spoke_tokyo
  vpc_id        = local.vpcs.jp_spoke
  peer_vpc_id   = local.vpcs.sg_hub
  peer_owner_id = local.account_ids.hub
  peer_region   = local.regions.singapore
  auto_accept   = false
  tags          = { Name = "jp-spoke-to-sg-hub" }
}

resource "aws_vpc_peering_connection_accepter" "jp_to_sg_hub" {
  vpc_peering_connection_id = aws_vpc_peering_connection.jp_to_sg_hub.id
  auto_accept               = true
  tags                      = { Name = "jp-spoke-to-sg-hub-accepter" }
}

resource "aws_route" "jp_spoke_to_sg_hub" {
  provider                  = aws.spoke_tokyo
  route_table_id            = local.rts.jp_spoke
  destination_cidr_block    = local.cidrs.sg_hub
  vpc_peering_connection_id = aws_vpc_peering_connection.jp_to_sg_hub.id
  depends_on                = [aws_vpc_peering_connection_accepter.jp_to_sg_hub]
}

resource "aws_route" "sg_hub_to_jp_spoke" {
  route_table_id            = local.rts.sg_hub
  destination_cidr_block    = local.cidrs.jp_spoke
  vpc_peering_connection_id = aws_vpc_peering_connection.jp_to_sg_hub.id
  depends_on                = [aws_vpc_peering_connection_accepter.jp_to_sg_hub]
}

# 5. Ireland Spoke <-> Singapore Hub
resource "aws_vpc_peering_connection" "ie_to_sg_hub" {
  provider      = aws.spoke_ireland
  vpc_id        = local.vpcs.ie_spoke
  peer_vpc_id   = local.vpcs.sg_hub
  peer_owner_id = local.account_ids.hub
  peer_region   = local.regions.singapore
  auto_accept   = false
  tags          = { Name = "ie-spoke-to-sg-hub" }
}

resource "aws_vpc_peering_connection_accepter" "ie_to_sg_hub" {
  vpc_peering_connection_id = aws_vpc_peering_connection.ie_to_sg_hub.id
  auto_accept               = true
  tags                      = { Name = "ie-spoke-to-sg-hub-accepter" }
}

resource "aws_route" "ie_spoke_to_sg_hub" {
  provider                  = aws.spoke_ireland
  route_table_id            = local.rts.ie_spoke
  destination_cidr_block    = local.cidrs.sg_hub
  vpc_peering_connection_id = aws_vpc_peering_connection.ie_to_sg_hub.id
  depends_on                = [aws_vpc_peering_connection_accepter.ie_to_sg_hub]
}

resource "aws_route" "sg_hub_to_ie_spoke" {
  route_table_id            = local.rts.sg_hub
  destination_cidr_block    = local.cidrs.ie_spoke
  vpc_peering_connection_id = aws_vpc_peering_connection.ie_to_sg_hub.id
  depends_on                = [aws_vpc_peering_connection_accepter.ie_to_sg_hub]
}
