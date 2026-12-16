# Deployment & Destroy Order

Each Terraform directory (`02-vpc` through `05-compute`) is an independent root with its own local state. Downstream stages read VPC, Subnet, and Route Table outputs from `../02-vpc/terraform.tfstate`.

## Apply Order

```bash
# 1. Build custom Ubuntu 24.04 AMI (no SSM Agent) and copy to all 3 regions
(cd 01-ami && packer init . && packer build -var-file=variables.pkrvars.hcl .)

# 2. Deploy VPCs, subnets, and route tables
(cd 02-vpc && terraform init && terraform apply)

# 3. Deploy intra-region and cross-region VPC peering + routes
(cd 03-peering && terraform init && terraform apply)

# 4. Deploy Interface VPC Endpoints, Security Groups, and Route 53 PHZs
(cd 04-endpoints && terraform init && terraform apply)

# 5. Deploy IAM Role, Spoke Security Groups, and EC2 instances
(cd 05-compute && terraform init && terraform apply)
```

## Destroy Order (Reverse)

```bash
(cd 05-compute   && terraform destroy)
(cd 04-endpoints && terraform destroy)
(cd 03-peering   && terraform destroy)
(cd 02-vpc       && terraform destroy)
```
