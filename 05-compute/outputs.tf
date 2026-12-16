output "instance_ids" {
  value = {
    singapore = aws_instance.sg_spoke.id
    tokyo     = aws_instance.jp_spoke.id
    ireland   = aws_instance.ie_spoke.id
  }
}

output "instance_private_ips" {
  value = {
    singapore = aws_instance.sg_spoke.private_ip
    tokyo     = aws_instance.jp_spoke.private_ip
    ireland   = aws_instance.ie_spoke.private_ip
  }
}

output "ssm_start_session_commands" {
  value = {
    singapore = "aws ssm start-session --target ${aws_instance.sg_spoke.id} --region ${local.regions.singapore}"
    tokyo     = "aws ssm start-session --target ${aws_instance.jp_spoke.id} --region ${local.regions.tokyo}"
    ireland   = "aws ssm start-session --target ${aws_instance.ie_spoke.id} --region ${local.regions.ireland}"
  }
}
