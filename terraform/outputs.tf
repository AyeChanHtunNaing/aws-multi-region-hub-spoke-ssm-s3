output "instance_ids" {
  value = {
    singapore = module.singapore.instance_id
    tokyo     = module.tokyo.instance_id
    ireland   = module.ireland.instance_id
  }
}

output "instance_private_ips" {
  value = {
    singapore = module.singapore.instance_private_ip
    tokyo     = module.tokyo.instance_private_ip
    ireland   = module.ireland.instance_private_ip
  }
}

output "ssm_start_session_commands" {
  value = {
    singapore = "aws ssm start-session --target ${module.singapore.instance_id} --region ${var.singapore_region}"
    tokyo     = "aws ssm start-session --target ${module.tokyo.instance_id} --region ${var.tokyo_region}"
    ireland   = "aws ssm start-session --target ${module.ireland.instance_id} --region ${var.ireland_region}"
  }
}
