# ==========================================================
# SINGAPORE (ap-southeast-1) — Hub + Spoke
# ==========================================================
data "aws_availability_zones" "sg" {
  state = "available"
}

resource "aws_vpc" "sg_hub" {
  cidr_block           = var.sg_hub_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "sg-hub-vpc" }
}

resource "aws_subnet" "sg_hub_private" {
  count             = 2
  vpc_id            = aws_vpc.sg_hub.id
  cidr_block        = cidrsubnet(var.sg_hub_cidr, 8, count.index + 1)
  availability_zone = data.aws_availability_zones.sg.names[count.index]
  tags              = { Name = "sg-hub-private-${count.index + 1}" }
}

resource "aws_route_table" "sg_hub" {
  vpc_id = aws_vpc.sg_hub.id
  tags   = { Name = "sg-hub-rt" }
}

resource "aws_route_table_association" "sg_hub" {
  count          = 2
  subnet_id      = aws_subnet.sg_hub_private[count.index].id
  route_table_id = aws_route_table.sg_hub.id
}

resource "aws_vpc" "sg_spoke" {
  cidr_block           = var.sg_spoke_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "sg-spoke-vpc" }
}

resource "aws_subnet" "sg_spoke_private" {
  vpc_id            = aws_vpc.sg_spoke.id
  cidr_block        = cidrsubnet(var.sg_spoke_cidr, 8, 1)
  availability_zone = data.aws_availability_zones.sg.names[0]
  tags              = { Name = "sg-spoke-private-1" }
}

resource "aws_route_table" "sg_spoke" {
  vpc_id = aws_vpc.sg_spoke.id
  tags   = { Name = "sg-spoke-rt" }
}

resource "aws_route_table_association" "sg_spoke" {
  subnet_id      = aws_subnet.sg_spoke_private.id
  route_table_id = aws_route_table.sg_spoke.id
}

# ==========================================================
# TOKYO (ap-northeast-1) — Hub + Spoke
# ==========================================================
data "aws_availability_zones" "jp" {
  provider = aws.tokyo
  state    = "available"
}

resource "aws_vpc" "jp_hub" {
  provider             = aws.tokyo
  cidr_block           = var.jp_hub_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "jp-hub-vpc" }
}

resource "aws_subnet" "jp_hub_private" {
  provider          = aws.tokyo
  count             = 2
  vpc_id            = aws_vpc.jp_hub.id
  cidr_block        = cidrsubnet(var.jp_hub_cidr, 8, count.index + 1)
  availability_zone = data.aws_availability_zones.jp.names[count.index]
  tags              = { Name = "jp-hub-private-${count.index + 1}" }
}

resource "aws_route_table" "jp_hub" {
  provider = aws.tokyo
  vpc_id   = aws_vpc.jp_hub.id
  tags     = { Name = "jp-hub-rt" }
}

resource "aws_route_table_association" "jp_hub" {
  provider       = aws.tokyo
  count          = 2
  subnet_id      = aws_subnet.jp_hub_private[count.index].id
  route_table_id = aws_route_table.jp_hub.id
}

resource "aws_vpc" "jp_spoke" {
  provider             = aws.tokyo
  cidr_block           = var.jp_spoke_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "jp-spoke-vpc" }
}

resource "aws_subnet" "jp_spoke_private" {
  provider          = aws.tokyo
  vpc_id            = aws_vpc.jp_spoke.id
  cidr_block        = cidrsubnet(var.jp_spoke_cidr, 8, 1)
  availability_zone = data.aws_availability_zones.jp.names[0]
  tags              = { Name = "jp-spoke-private-1" }
}

resource "aws_route_table" "jp_spoke" {
  provider = aws.tokyo
  vpc_id   = aws_vpc.jp_spoke.id
  tags     = { Name = "jp-spoke-rt" }
}

resource "aws_route_table_association" "jp_spoke" {
  provider       = aws.tokyo
  subnet_id      = aws_subnet.jp_spoke_private.id
  route_table_id = aws_route_table.jp_spoke.id
}

# ==========================================================
# IRELAND (eu-west-1) — Hub + Spoke
# ==========================================================
data "aws_availability_zones" "ie" {
  provider = aws.ireland
  state    = "available"
}

resource "aws_vpc" "ie_hub" {
  provider             = aws.ireland
  cidr_block           = var.ie_hub_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "ie-hub-vpc" }
}

resource "aws_subnet" "ie_hub_private" {
  provider          = aws.ireland
  count             = 2
  vpc_id            = aws_vpc.ie_hub.id
  cidr_block        = cidrsubnet(var.ie_hub_cidr, 8, count.index + 1)
  availability_zone = data.aws_availability_zones.ie.names[count.index]
  tags              = { Name = "ie-hub-private-${count.index + 1}" }
}

resource "aws_route_table" "ie_hub" {
  provider = aws.ireland
  vpc_id   = aws_vpc.ie_hub.id
  tags     = { Name = "ie-hub-rt" }
}

resource "aws_route_table_association" "ie_hub" {
  provider       = aws.ireland
  count          = 2
  subnet_id      = aws_subnet.ie_hub_private[count.index].id
  route_table_id = aws_route_table.ie_hub.id
}

resource "aws_vpc" "ie_spoke" {
  provider             = aws.ireland
  cidr_block           = var.ie_spoke_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "ie-spoke-vpc" }
}

resource "aws_subnet" "ie_spoke_private" {
  provider          = aws.ireland
  vpc_id            = aws_vpc.ie_spoke.id
  cidr_block        = cidrsubnet(var.ie_spoke_cidr, 8, 1)
  availability_zone = data.aws_availability_zones.ie.names[0]
  tags              = { Name = "ie-spoke-private-1" }
}

resource "aws_route_table" "ie_spoke" {
  provider = aws.ireland
  vpc_id   = aws_vpc.ie_spoke.id
  tags     = { Name = "ie-spoke-rt" }
}

resource "aws_route_table_association" "ie_spoke" {
  provider       = aws.ireland
  subnet_id      = aws_subnet.ie_spoke_private.id
  route_table_id = aws_route_table.ie_spoke.id
}
