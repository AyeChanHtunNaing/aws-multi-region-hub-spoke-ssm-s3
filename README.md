# Multi-Region Hub-and-Spoke VPC (Singapore, Tokyo, Ireland) — SSM & Centralized S3

Private EC2 instances across **3 AWS Regions** (**Singapore**, **Tokyo**, and **Ireland**) are managed via **AWS Systems Manager Session Manager** with **no Internet Gateway, no NAT Gateway, no public IPs, and no SSH**.

- **Regional Hubs:** Each region has a Hub VPC hosting its own `ssm`, `ssmmessages`, and `ec2messages` Interface Endpoints (`private_dns_enabled = false`) across 2 AZs.
- **Centralized S3 Endpoint:** Only **Singapore Hub** hosts the `s3` Interface Endpoint (`com.amazonaws.ap-southeast-1.s3`).
- **Custom Packer AMI:** Ubuntu 24.04 with `amazon-ssm-agent` removed, copied to all 3 regions.
- **Bootstrap over Private Network:** At first boot, each Spoke EC2 downloads `amazon-ssm-agent.deb` from Singapore S3 over **VPC Peering** (intra-region for Singapore; cross-region for Tokyo and Ireland) and **Route 53 Private Hosted Zones**.

## IP Plan

| Region | Hub CIDR | Spoke CIDR |
| :--- | :--- | :--- |
| Singapore (`ap-southeast-1`) | `10.0.0.0/16` | `10.10.0.0/16` |
| Tokyo (`ap-northeast-1`) | `172.16.0.0/16` | `172.17.0.0/16` |
| Ireland (`eu-west-1`) | `192.168.0.0/16` | `192.169.0.0/16` |

## Deployment

### 1. Build Custom AMI (Packer)
```bash
cd packer
packer init .
packer build -var-file=variables.pkrvars.hcl .
```

### 2. Deploy Infrastructure (Terraform)
```bash
cd ../terraform
terraform init
terraform validate
terraform plan
terraform apply
```

### 3. Verify & Connect
Wait 2–3 minutes for `user_data` to download and start `amazon-ssm-agent`, then connect:
```bash
terraform output ssm_start_session_commands
aws ssm start-session --target <instance-id> --region <region>
```

Inside any instance:
```bash
cat /var/log/ssm-bootstrap.log
nslookup s3.ap-southeast-1.amazonaws.com
```

### 4. Cleanup
```bash
terraform destroy
```
