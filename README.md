# Cross-Account Multi-Region Hub-and-Spoke (SSM & Centralized S3)

This guide covers deploying the **3-Region Hub-and-Spoke** architecture across **two separate AWS accounts**:

- **Hub Account (Account A):** Hosts the 3 Hub VPCs, regional SSM Interface Endpoints (`ssm`, `ssmmessages`, `ec2messages`), the centralized Singapore S3 Interface Endpoint, Route 53 Private Hosted Zones (PHZs), and the custom Packer AMIs.
- **Spoke Account (Account B):** Hosts the 3 Spoke VPCs, Spoke IAM Role/Instance Profile, Spoke Security Groups, and private EC2 instances (with no internet access, no NAT/IGW, and no local VPC endpoints).

---

## Architecture

![Cross-Account Multi-Region Hub-and-Spoke Architecture](assets/architecture.png)

> Editable Excalidraw source: [assets/architecture.excalidraw](assets/architecture.excalidraw) (open in [excalidraw.com](https://excalidraw.com) or VS Code Excalidraw extension).

---

## Resource Ownership by Account

| Component | Hub Account (Account A) | Spoke Account (Account B) |
| :--- | :--- | :--- |
| **Custom AMI (`01-ami`)** | Built & stored in `ap-southeast-1`, `ap-northeast-1`, `eu-west-1` | Granted launch permission via `aws_ami_launch_permission` |
| **VPCs & Subnets (`02-vpc`)** | `sg-hub-vpc` (`10.0.0.0/16`), `jp-hub-vpc` (`172.16.0.0/16`), `ie-hub-vpc` (`192.168.0.0/16`) | `sg-spoke-vpc` (`10.10.0.0/16`), `jp-spoke-vpc` (`172.17.0.0/16`), `ie-spoke-vpc` (`192.169.0.0/16`) |
| **VPC Peering (`03-peering`)** | Accepts all 5 peerings (`aws_vpc_peering_connection_accepter`) & Hub routes | Initiates all 5 peerings (`peer_owner_id`, `auto_accept = false`) & Spoke routes |
| **Endpoints & DNS (`04-endpoints`)** | Regional SSM endpoints, SG S3 endpoint, PHZs, and `aws_route53_vpc_association_authorization` | Accepts PHZ associations (`aws_route53_zone_association`) |
| **Compute & IAM (`05-compute`)** | Shares AMIs (`aws_ami_launch_permission`) | Spoke IAM role/instance profile, Spoke SGs, Spoke EC2 instances |

---

## How Cross-Account Connectivity Works

1. **Single Configuration Point (`02-vpc`)**:
   You pass `hub_profile` and `spoke_profile` once in `02-vpc`. `02-vpc` resolves both AWS account IDs via `data.aws_caller_identity` and exports `account_ids`, `profiles`, and `is_cross_account` to `../02-vpc/terraform.tfstate`. Downstream stages (`03-peering`, `04-endpoints`, `05-compute`) read these values automatically.
2. **Cross-Account VPC Peering (`03-peering`)**:
   Cross-account peering cannot use `auto_accept = true` even within the same region. Each Spoke VPC requests peering with `peer_owner_id = local.account_ids.hub` and `auto_accept = false`, and the Hub account accepts it with `aws_vpc_peering_connection_accepter`.
3. **Cross-Account Route 53 PHZ Handshake (`04-endpoints`)**:
   When `is_cross_account` is `true`, the Hub account authorizes each Spoke VPC via `aws_route53_vpc_association_authorization` (including cross-region `vpc_region` for Tokyo and Ireland on the centralized Singapore S3 PHZ), and the Spoke account completes the association via `aws_route53_zone_association`.
4. **Automatic AMI Sharing (`05-compute`)**:
   `05-compute` looks up the custom AMIs in the Hub account and creates `aws_ami_launch_permission` resources for the Spoke account before launching the Spoke EC2 instances. (Optionally, you can also pass `ami_users` at Packer build time in `01-ami`.)

---

## Prerequisites

Configure two named AWS CLI profiles in `~/.aws/credentials` or `~/.aws/config` (e.g., `hub` and `spoke`) with permissions in their respective accounts across `ap-southeast-1`, `ap-northeast-1`, and `eu-west-1`:

```bash
aws sts get-caller-identity --profile hub
aws sts get-caller-identity --profile spoke
```

---

## Deployment

### 1. Build the Custom AMI in the Hub Account (`01-ami`)

Build using the Hub account profile (add `-var 'ami_users=["<SPOKE_ACCOUNT_ID>"]'` if you also want Packer to share the AMI at build time, though `05-compute` handles this automatically):

```bash
cd 01-ami
packer init .
AWS_PROFILE=hub packer build -var-file=variables.pkrvars.hcl .
```

### 2. Deploy the Terraform Stages (`02-vpc` → `05-compute`)

Set `hub_profile` and `spoke_profile` in `02-vpc` (either via `-var` or a `02-vpc/terraform.tfvars` file):

```bash
(cd 02-vpc       && terraform init && terraform apply -var="hub_profile=hub" -var="spoke_profile=spoke")
(cd 03-peering   && terraform init && terraform apply)
(cd 04-endpoints && terraform init && terraform apply)
(cd 05-compute   && terraform init && terraform apply)
```

Wait **2–3 minutes** after `05-compute` finishes so each Spoke EC2 instance can download `amazon-ssm-agent.deb` from Singapore S3 over the cross-account VPC peering and register with its regional SSM endpoint.

---

## Verification

### 1. Check SSM Online Status in the Spoke Account

```bash
aws ssm describe-instance-information --profile spoke --region ap-southeast-1 --query "InstanceInformationList[*].[InstanceId,PingStatus,IPAddress]" --output table
aws ssm describe-instance-information --profile spoke --region ap-northeast-1 --query "InstanceInformationList[*].[InstanceId,PingStatus,IPAddress]" --output table
aws ssm describe-instance-information --profile spoke --region eu-west-1      --query "InstanceInformationList[*].[InstanceId,PingStatus,IPAddress]" --output table
```

### 2. Connect via Session Manager (Spoke Account)

`05-compute` automatically includes `--profile <spoke_profile>` in its output:

```bash
cd 05-compute
terraform output ssm_start_session_commands
aws ssm start-session --target <instance-id> --region <region> --profile spoke
```

### 3. Verify Inside Any Spoke Instance

```bash
cat /var/log/ssm-install.log
nslookup s3.ap-southeast-1.amazonaws.com
nslookup ssm.ap-northeast-1.amazonaws.com   # on Tokyo EC2
nslookup ssm.eu-west-1.amazonaws.com        # on Ireland EC2
ping -c 2 -W 2 8.8.8.8                      # expected to fail (no internet)
```

---

## Cleanup

Destroy in reverse order:

```bash
(cd 05-compute   && terraform destroy)
(cd 04-endpoints && terraform destroy)
(cd 03-peering   && terraform destroy)
(cd 02-vpc       && terraform destroy -var="hub_profile=hub" -var="spoke_profile=spoke")
```
