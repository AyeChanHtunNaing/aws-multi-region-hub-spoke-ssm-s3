data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

# --- Hub VPC (holds centralized Interface Endpoints) ---
resource "aws_vpc" "hub" {
  cidr_block           = var.hub_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.region_label}-hub-vpc"
  }
}

resource "aws_subnet" "hub_private" {
  count             = 2
  vpc_id            = aws_vpc.hub.id
  cidr_block        = cidrsubnet(var.hub_cidr, 8, count.index + 1)
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "${var.region_label}-hub-private-${count.index + 1}"
  }
}

resource "aws_route_table" "hub" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "${var.region_label}-hub-rt"
  }
}

resource "aws_route_table_association" "hub" {
  count          = 2
  subnet_id      = aws_subnet.hub_private[count.index].id
  route_table_id = aws_route_table.hub.id
}

# --- Spoke VPC (holds private EC2, zero endpoints, zero IGW/NAT) ---
resource "aws_vpc" "spoke" {
  cidr_block           = var.spoke_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.region_label}-spoke-vpc"
  }
}

resource "aws_subnet" "spoke_private" {
  vpc_id            = aws_vpc.spoke.id
  cidr_block        = cidrsubnet(var.spoke_cidr, 8, 1)
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "${var.region_label}-spoke-private-1"
  }
}

resource "aws_route_table" "spoke" {
  vpc_id = aws_vpc.spoke.id

  tags = {
    Name = "${var.region_label}-spoke-rt"
  }
}

resource "aws_route_table_association" "spoke" {
  subnet_id      = aws_subnet.spoke_private.id
  route_table_id = aws_route_table.spoke.id
}
