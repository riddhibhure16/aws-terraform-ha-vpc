# AWS High-Availability VPC with Terraform

A production-shaped, two-AZ AWS architecture as code: **VPC with public/private
subnets, Application Load Balancer, Auto Scaling EC2 app tier, Multi-AZ RDS
MySQL, least-privilege IAM/security groups, and CloudWatch alarms**.

> In my cloud role I managed 50+ AWS VPCs and standardised provisioning with
> Terraform/CloudFormation, cutting manual configuration effort by 40%. This
> repo is a clean, self-contained reference of that pattern.

## Architecture

```mermaid
flowchart TB
    NET[Internet] --> ALB[ALB\npublic subnets, 2 AZs]
    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph AZ1["AZ-1"]
            PUB1[Public subnet] --- PRIV1[Private subnet\nEC2 app]
        end
        subgraph AZ2["AZ-2"]
            PUB2[Public subnet] --- PRIV2[Private subnet\nEC2 app]
        end
        NAT[NAT Gateway] --- PUB1
        PRIV1 --> RDS[(RDS MySQL Multi-AZ\nprivate subnets)]
        PRIV2 --> RDS
    end
    ALB --> PRIV1
    ALB --> PRIV2
    PRIV1 -. egress via NAT .-> NAT
    PRIV2 -. egress via NAT .-> NAT
    CW[CloudWatch alarms\nALB 5xx · RDS CPU · storage] --> SNS[SNS email]
```

## Design decisions

- **Tier isolation** — security groups chain internet → ALB → app → RDS; each
  tier accepts traffic only from the tier in front. No SSH ingress at all:
  shell access is via SSM Session Manager.
- **No secrets in code** — the RDS master password is generated and managed by
  RDS in Secrets Manager (`manage_master_user_password`).
- **IMDSv2 required** on instances; encrypted gp3 storage; 7-day RDS backups.
- **Scaling** — ASG target-tracking on 60% average CPU, ELB health checks,
  rolling instance refresh.
- **Monitoring** — CloudWatch alarms for ALB 5xx, RDS CPU and low storage,
  notified via SNS email.

## Cost / FinOps notes

- Defaults are dev-sized (`t3.micro`, `db.t3.micro`, ASG min 2).
- A **single NAT gateway** keeps dev cost down (~$32/mo + data); for production
  HA, use one NAT per AZ so an AZ event cannot cut egress for other AZs.
- ALB + Multi-AZ RDS are the other fixed costs — `terraform destroy` when done
  experimenting. Tagging (`Project/Environment/Owner`) is applied by default
  so Cost Explorer can attribute every rupee/dollar.

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars   # set alarm_email
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply        # outputs the ALB DNS name
terraform destroy      # when finished
```

## Files

| File | Contents |
|---|---|
| `vpc.tf` | VPC, IGW, public/private subnets (2 AZ), NAT, route tables |
| `security_groups.tf` | ALB / app / DB security-group chain |
| `compute.tf` | ALB, target group, launch template, ASG + scaling policy |
| `database.tf` | RDS MySQL Multi-AZ, Secrets-Manager-managed password |
| `iam.tf` | EC2 role: SSM + CloudWatch agent only |
| `monitoring.tf` | SNS topic + CloudWatch alarms |
| `variables.tf` / `outputs.tf` | Inputs (region, sizing) and outputs |

## What I learned

- HA is mostly subnet/AZ discipline plus health checks that actually replace
  bad instances (ELB health check type on the ASG).
- Least privilege is a design habit: security-group references beat CIDR ranges.
- FinOps belongs in the design review — NAT gateways and idle ALBs quietly
  dominate small-account bills.

## Author

Riddhi Sunil Bhure — AWS Cloud Engineer (Solutions Architect – Associate) ·
[LinkedIn](https://linkedin.com/in/riddhibhure)
