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

locals {
  spoke_profile_flag = local.profiles.spoke != null ? " --profile ${local.profiles.spoke}" : ""
}

output "ssm_start_session_commands" {
  value = {
    singapore = "aws ssm start-session --target ${aws_instance.sg_spoke.id} --region ${local.regions.singapore}${local.spoke_profile_flag}"
    tokyo     = "aws ssm start-session --target ${aws_instance.jp_spoke.id} --region ${local.regions.tokyo}${local.spoke_profile_flag}"
    ireland   = "aws ssm start-session --target ${aws_instance.ie_spoke.id} --region ${local.regions.ireland}${local.spoke_profile_flag}"
  }
}
