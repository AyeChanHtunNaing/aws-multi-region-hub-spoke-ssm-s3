# Same-region VPC Peering between Spoke and Hub
resource "aws_vpc_peering_connection" "spoke_to_hub" {
  vpc_id      = aws_vpc.spoke.id
  peer_vpc_id = aws_vpc.hub.id
  auto_accept = true

  tags = {
    Name = "${var.region_label}-spoke-to-hub"
  }
}

resource "aws_route" "spoke_to_hub" {
  route_table_id            = aws_route_table.spoke.id
  destination_cidr_block    = var.hub_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke_to_hub.id
}

resource "aws_route" "hub_to_spoke" {
  route_table_id            = aws_route_table.hub.id
  destination_cidr_block    = var.spoke_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.spoke_to_hub.id
}
