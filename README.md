# Multi-Region Hub-and-Spoke VPC (Singapore, Tokyo, Ireland) — SSM & Centralized S3

This project deploys a **zero-internet, multi-region Hub-and-Spoke AWS architecture** across **Singapore (`ap-southeast-1`)**, **Tokyo (`ap-northeast-1`)**, and **Ireland (`eu-west-1`)** using **Packer** and **Terraform**.

Private EC2 instances in every Spoke VPC have **no Internet Gateway, no NAT Gateway, no public IP addresses, no SSH port 22, and no local VPC endpoints**. They boot from a custom Ubuntu 24.04 AMI with `amazon-ssm-agent` removed, download the agent from Amazon S3 through **Singapore's centralized S3 Interface Endpoint** over **cross-region VPC peering**, and register with **AWS Systems Manager Session Manager** through their regional Hub VPCs.

---

## Architecture

![Multi-Region Hub-and-Spoke Architecture](docs/architecture.png)

<details>
<summary>Mermaid Overview</summary>

```mermaid
flowchart LR
  subgraph SG["Singapore (ap-southeast-1)"]
    SGHUB["sg-hub-vpc 10.0.0.0/16<br/>Endpoints: ssm, ssmmessages, ec2messages<br/>+ Centralized S3 Interface Endpoint"]
    SGSPOKE["sg-spoke-vpc 10.10.0.0/16<br/>Private EC2"]
    SGSPOKE <-- "Same-Region Peering (SSM + S3)" --> SGHUB
  end

  subgraph JP["Tokyo (ap-northeast-1)"]
    JPHUB["jp-hub-vpc 172.16.0.0/16<br/>Endpoints: ssm, ssmmessages, ec2messages"]
    JPSPOKE["jp-spoke-vpc 172.17.0.0/16<br/>Private EC2"]
    JPSPOKE <-- "Same-Region Peering (SSM)" --> JPHUB
  end

  subgraph IE["Ireland (eu-west-1)"]
    IEHUB["ie-hub-vpc 192.168.0.0/16<br/>Endpoints: ssm, ssmmessages, ec2messages"]
    IESPOKE["ie-spoke-vpc 192.169.0.0/16<br/>Private EC2"]
    IESPOKE <-- "Same-Region Peering (SSM)" --> IEHUB
  end

  JPSPOKE <-. "Cross-Region Peering (S3 only)" .-> SGHUB
  IESPOKE <-. "Cross-Region Peering (S3 only)" .-> SGHUB
```

</details>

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
| **Reusable `regional-hub-spoke` module** | Eliminates duplicating VPC, peering, endpoint, and PHZ code across 3 regions; everything deploys and destroys in a single `terraform apply` / `destroy`. |
| **`private_dns_enabled = false` + Route 53 PHZs** | AWS-managed private DNS on an Interface Endpoint only works inside its own Hub VPC. Custom PHZs can be associated with Spoke VPCs (including cross-region). |
| **Centralized S3 Interface Endpoint (not Gateway)** | S3 Gateway Endpoints cannot be accessed across VPC Peering. An S3 Interface Endpoint gets private ENI IPs in Singapore Hub that peered Spokes in Tokyo and Ireland can reach. |
| **Strip `*.` from S3 Endpoint DNS (`replace(..., "*.", "")`)** | S3 Interface Endpoint `dns_entry[0].dns_name` includes a leading `*.`, which is invalid as a Route 53 Alias target unless stripped. Both apex and wildcard A records are created. |
| **Packer AMI without SSM Agent + `user_data` retry loop** | Proves private S3 connectivity works at boot time. The retry loop handles the brief delay while cross-region peering routes and PHZ associations propagate. |

---

## Repository Structure

```text
.
├── packer/
│   ├── ubuntu-no-ssm.pkr.hcl          # Builds Ubuntu 24.04 without SSM Agent & copies to all 3 regions
│   ├── variables.pkr.hcl              # Packer variable definitions
│   └── variables.pkrvars.hcl          # Default region/owner values
└── terraform/
    ├── versions.tf                    # Terraform >= 1.5.0, AWS provider >= 6.0.0
    ├── providers.tf                   # Default (Singapore), aws.tokyo, aws.ireland
    ├── variables.tf                   # Regions, CIDRs, AMI tag, instance type
    ├── main.tf                        # Shared IAM role, 3 region module calls, cross-region peerings & S3 PHZ links
    ├── outputs.tf                     # Instance IDs, private IPs, start-session commands
    └── modules/
        └── regional-hub-spoke/
            ├── versions.tf
            ├── variables.tf
            ├── vpc.tf                 # Hub VPC (2 AZ private subnets) + Spoke VPC (1 private subnet)
            ├── peering.tf             # Same-region Spoke <-> Hub VPC Peering & routes
            ├── security.tf            # SSM Endpoint SG, S3 Endpoint SG (SG only), Spoke EC2 SG (443 egress only)
            ├── endpoints.tf           # ssm, ssmmessages, ec2messages (+ s3 when enable_s3_endpoint = true)
            ├── route53.tf             # Private Hosted Zones & Alias records
            ├── compute.tf             # AMI lookup + Spoke EC2 with S3 SSM Agent bootstrap
            └── outputs.tf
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
cd packer
packer init .
packer build -var-file=variables.pkrvars.hcl .
```

### 2. Deploy the Infrastructure (Terraform)

```bash
cd ../terraform
terraform init
terraform validate
terraform plan
terraform apply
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
terraform output ssm_start_session_commands
aws ssm start-session --target <instance-id> --region <region>
```

### 3. Verify Private DNS, Bootstrap Log, and No Internet Inside Any Instance

```bash
# Confirm SSM Agent downloaded from Singapore S3 over private network
cat /var/log/ssm-bootstrap.log

# Confirm S3 resolves to Singapore Hub private IP (10.0.x.x)
nslookup s3.ap-southeast-1.amazonaws.com

# Confirm regional SSM resolves to local Hub private IP
nslookup ssm.ap-northeast-1.amazonaws.com   # on Tokyo EC2 (172.16.x.x)
nslookup ssm.eu-west-1.amazonaws.com        # on Ireland EC2 (192.168.x.x)

# Confirm no internet access
ping -c 2 -W 2 8.8.8.8
```

---

## Cleanup

> **Cost warning:** Interface VPC Endpoints incur hourly and data-processing charges across all 3 regions. Destroy the stack when you finish testing.

```bash
cd terraform
terraform destroy
```
