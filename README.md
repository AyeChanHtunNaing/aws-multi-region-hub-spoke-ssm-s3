# Multi-Region Hub-and-Spoke VPC (Singapore, Tokyo, Ireland) — SSM & Centralized S3

This project deploys a **zero-internet, multi-region Hub-and-Spoke AWS architecture** across **Singapore (`ap-southeast-1`)**, **Tokyo (`ap-northeast-1`)**, and **Ireland (`eu-west-1`)** using **Packer** and **Terraform**.

Private EC2 instances in every Spoke VPC have **no Internet Gateway, no NAT Gateway, no public IP addresses, no SSH port 22, and no local VPC endpoints**. They boot from a custom Ubuntu 24.04 AMI with `amazon-ssm-agent` removed, download the agent from Amazon S3 through **Singapore's centralized S3 Interface Endpoint** over **cross-region VPC peering**, and register with **AWS Systems Manager Session Manager** through their regional Hub VPCs.

---

## Architecture

![Multi-Region Hub-and-Spoke Architecture](assets/architecture.png)

---

## Traffic Flows

| From | Traffic | Destination | Network Path |
| :--- | :--- | :--- | :--- |
| Singapore Spoke | SSM (`ssm`, `ssmmessages`, `ec2messages`) | Singapore Hub | Same-Region VPC Peering |
| Singapore Spoke | SSM Agent download (`s3.ap-southeast-1.amazonaws.com`) | Singapore Hub S3 Endpoint | Same-Region VPC Peering |
| Tokyo Spoke | SSM (`ssm`, `ssmmessages`, `ec2messages`) | Tokyo Hub | Same-Region VPC Peering |
| Tokyo Spoke | SSM Agent download (`s3.ap-southeast-1.amazonaws.com`) | **Singapore Hub** S3 Endpoint | Cross-Region VPC Peering |
| Ireland Spoke | SSM (`ssm`, `ssmmessages`, `ec2messages`) | Ireland Hub | Same-Region VPC Peering |
| Ireland Spoke | SSM Agent download (`s3.ap-southeast-1.amazonaws.com`) | **Singapore Hub** S3 Endpoint | Cross-Region VPC Peering |

---

## IP Addressing Plan (Non-Overlapping CIDRs)

| Region | Hub VPC | Hub Subnets (2 AZs) | Spoke VPC | Spoke Subnet |
| :--- | :--- | :--- | :--- | :--- |
| Singapore (`ap-southeast-1`) | `10.0.0.0/16` | `10.0.1.0/24`, `10.0.2.0/24` | `10.10.0.0/16` | `10.10.1.0/24` |
| Tokyo (`ap-northeast-1`) | `172.16.0.0/16` | `172.16.1.0/24`, `172.16.2.0/24` | `172.17.0.0/16` | `172.17.1.0/24` |
| Ireland (`eu-west-1`) | `192.168.0.0/16` | `192.168.1.0/24`, `192.168.2.0/24` | `192.169.0.0/16` | `192.169.1.0/24` |

---

## Why This Design?

| Design Choice | Reason |
| :--- | :--- |
| **Staged directories (`01-ami` → `05-compute`)** | Clean separation by lifecycle (AMI, VPC, Peering, Endpoints/DNS, Compute) linked via `terraform_remote_state` so each layer can be applied or destroyed independently. |
| **`private_dns_enabled = false` + Route 53 PHZs** | AWS-managed private DNS on an Interface Endpoint only works inside its own Hub VPC. Custom PHZs can be associated with Spoke VPCs (including cross-region). |
| **Centralized S3 Interface Endpoint (not Gateway)** | S3 Gateway Endpoints cannot be accessed across VPC Peering. An S3 Interface Endpoint gets private ENI IPs in Singapore Hub that peered Spokes in Tokyo and Ireland can reach. |
| **Strip `*.` from S3 Endpoint DNS (`replace(..., "*.", "")`)** | S3 Interface Endpoint `dns_entry[0].dns_name` includes a leading `*.`, which is invalid as a Route 53 Alias target unless stripped. Both apex and wildcard A records are created. |
| **Packer AMI without SSM Agent + `user_data` retry loop** | Proves private S3 connectivity works at boot time. The retry loop handles the brief delay while cross-region peering routes and PHZ associations propagate. |

---

## Repository Structure

```text
.
├── 01-ami/
│   ├── ubuntu-no-ssm.pkr.hcl          # Builds Ubuntu 24.04 without SSM Agent & copies to all 3 regions
│   ├── variables.pkr.hcl              # Packer variable definitions
│   └── variables.pkrvars.hcl          # Default region/owner values
├── 02-vpc/                            # 6 VPCs (3 Hubs + 3 Spokes), private subnets (2 AZs/Hub), route tables
├── 03-peering/                        # 3 same-region + 2 cross-region VPC peerings & routes
├── 04-endpoints/                      # Regional SSM endpoints, central SG S3 endpoint, SGs, Route 53 PHZs
├── 05-compute/                        # Shared IAM Role, Spoke SGs, and 3 EC2s (SSM Agent auto-install via S3)
├── assets/
│   └── architecture.png               # Architecture diagram
├── manual.md                          # Exact apply and destroy order
└── README.md
```

---

## Prerequisites

- [Packer](https://developer.hashicorp.com/packer/install) (`>= 1.10`)
- [Terraform](https://developer.hashicorp.com/terraform/install) (`>= 1.5.0`)
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configured with credentials for `ap-southeast-1`, `ap-northeast-1`, and `eu-west-1`
- [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html)

---

## Deployment

### 1. Build the Custom AMI (Packer)

Builds an Ubuntu 24.04 AMI in Singapore with `amazon-ssm-agent` removed and copies it automatically to Tokyo and Ireland:

```bash
cd 01-ami
packer init .
packer build -var-file=variables.pkrvars.hcl .
```

### 2. Deploy the Infrastructure in Order (Terraform)

See [manual.md](manual.md) for details. Each stage reads outputs from `../02-vpc/terraform.tfstate`.

```bash
(cd 02-vpc       && terraform init && terraform apply)
(cd 03-peering   && terraform init && terraform apply)
(cd 04-endpoints && terraform init && terraform apply)
(cd 05-compute   && terraform init && terraform apply)
```

Wait **2–3 minutes** after `terraform apply` finishes so each Spoke EC2 can download and install `amazon-ssm-agent.deb` from Singapore S3 and register with its regional SSM service.

---

## Verification

### 1. Check SSM Online Status in Each Region

```bash
aws ssm describe-instance-information --region ap-southeast-1 --query "InstanceInformationList[*].[InstanceId,PingStatus,IPAddress]" --output table
aws ssm describe-instance-information --region ap-northeast-1 --query "InstanceInformationList[*].[InstanceId,PingStatus,IPAddress]" --output table
aws ssm describe-instance-information --region eu-west-1      --query "InstanceInformationList[*].[InstanceId,PingStatus,IPAddress]" --output table
```

### 2. Connect via Session Manager

```bash
cd 05-compute
terraform output ssm_start_session_commands
aws ssm start-session --target <instance-id> --region <region>
```

### 3. Verify Private DNS, SSM Install Log, and No Internet Inside Any Instance

```bash
# Confirm SSM Agent downloaded from Singapore S3 over private network
cat /var/log/ssm-install.log

# Confirm S3 resolves to Singapore Hub private IP (10.0.x.x)
nslookup s3.ap-southeast-1.amazonaws.com

# Confirm regional SSM resolves to local Hub private IP
nslookup ssm.ap-northeast-1.amazonaws.com   # on Tokyo EC2 (172.16.x.x)
nslookup ssm.eu-west-1.amazonaws.com        # on Ireland EC2 (192.168.x.x)

# Confirm no internet access
ping -c 2 -W 2 8.8.8.8
```

---

## Verification Evidence

### 1. Packer Custom AMI (No SSM Agent, Copied to All 3 Regions)
![Packer AMI Build](assets/evidence/01-packer-ami.png)

### 2. Same-Region & Cross-Region VPC Peering
![VPC Peering Connections](assets/evidence/02-vpc-peering.png)

### 3. VPC Interface Endpoints & `private_dns_enabled = false`
![Singapore Interface Endpoints](assets/evidence/03-singapore-endpoints.png)
![S3 Endpoint Private DNS Disabled](assets/evidence/04-s3-endpoint-private-dns-disabled.png)

### 4. Route 53 Private Hosted Zones & Cross-Region S3 PHZ Association
![Route 53 Private Hosted Zones](assets/evidence/05-route53-private-hosted-zones.png)
![S3 PHZ Associated VPCs](assets/evidence/06-s3-phz-associated-vpcs.png)

### 5. SSM Online Status Across All 3 Regions
![SSM Online Status](assets/evidence/07-ssm-online-status.png)

### 6. Session Manager & Private S3 Agent Install Proof
**Tokyo (`ap-northeast-1`):**
![Tokyo SSM Session](assets/evidence/08-tokyo-ssm-session.png)

**Ireland (`eu-west-1`):**
![Ireland SSM Session](assets/evidence/09-ireland-ssm-session.png)

**Singapore (`ap-southeast-1`):**
![Singapore SSM Session](assets/evidence/10-singapore-ssm-session.png)

### 7. Route Tables Across All 3 Regions
<details>
<summary>Singapore, Tokyo, and Ireland Route Tables (Hub & Spoke)</summary>

**Singapore (`ap-southeast-1`):**
![sg-hub-rt](assets/evidence/11-sg-hub-rt.png)
![sg-spoke-rt](assets/evidence/12-sg-spoke-rt.png)

**Tokyo (`ap-northeast-1`):**
![jp-hub-rt](assets/evidence/13-jp-hub-rt.png)
![jp-spoke-rt](assets/evidence/14-jp-spoke-rt.png)

**Ireland (`eu-west-1`):**
![ie-hub-rt](assets/evidence/15-ie-hub-rt.png)
![ie-spoke-rt](assets/evidence/16-ie-spoke-rt.png)

</details>

### 8. Security Groups Across All 3 Regions
<details>
<summary>Endpoint Inbound Rules & Spoke EC2 Outbound Rules</summary>

**Singapore (`ap-southeast-1`):**
![singapore-s3-endpoint-sg](assets/evidence/17-singapore-s3-endpoint-sg.png)
![singapore-ssm-endpoints-sg](assets/evidence/18-singapore-ssm-endpoints-sg.png)
![singapore-spoke-ec2-sg](assets/evidence/19-singapore-spoke-ec2-sg.png)

**Tokyo (`ap-northeast-1`):**
![jp-ssm-endpoints-sg](assets/evidence/20-jp-ssm-endpoints-sg.png)
![jp-spoke-ec2-sg](assets/evidence/21-jp-spoke-ec2-sg.png)

**Ireland (`eu-west-1`):**
![ie-ssm-endpoints-sg](assets/evidence/22-ie-ssm-endpoints-sg.png)
![ie-spoke-ec2-sg](assets/evidence/23-ie-spoke-ec2-sg.png)

</details>

---

## Cleanup

> **Cost warning:** Interface VPC Endpoints incur hourly and data-processing charges across all 3 regions. Destroy the stack when you finish testing.

```bash
(cd 05-compute   && terraform destroy)
(cd 04-endpoints && terraform destroy)
(cd 03-peering   && terraform destroy)
(cd 02-vpc       && terraform destroy)
```
