output "region" {
  value = data.aws_region.current.region
}

output "hub_vpc_id" {
  value = aws_vpc.hub.id
}

output "hub_route_table_id" {
  value = aws_route_table.hub.id
}

output "spoke_vpc_id" {
  value = aws_vpc.spoke.id
}

output "spoke_route_table_id" {
  value = aws_route_table.spoke.id
}

output "s3_phz_id" {
  value = var.enable_s3_endpoint ? aws_route53_zone.s3[0].zone_id : null
}

output "instance_id" {
  value = aws_instance.spoke.id
}

output "instance_private_ip" {
  value = aws_instance.spoke.private_ip
}
