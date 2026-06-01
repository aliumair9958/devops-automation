# DevOps Automation — Terraform + Ansible + CloudWatch

> One command to provision, configure, and monitor an AWS EC2 server — then destroy it when done.

## Architecture

```
terraform apply → EC2 spins up
       ↓
Ansible playbook → installs & configures CloudWatch Agent
       ↓
CloudWatch → collects CPU, RAM, Disk, Swap metrics
       ↓
SNS → sends email alerts when thresholds breached
       ↓
terraform destroy → everything gone, zero charges
```

## What This Project Does

- **Terraform** provisions a production-ready AWS EC2 instance with Security Groups, Elastic IP, and SNS alerting
- **Ansible** connects to the fresh server and installs + configures the CloudWatch Agent automatically
- **CloudWatch** monitors CPU, RAM, Disk, and Swap every 60 seconds
- **SNS** sends email alerts when:
  - CPU exceeds 70%
  - Disk exceeds 80%
- **Logs** collected from syslog and auth.log into CloudWatch Log Groups

## Project Structure

```
devops-automation/
├── terraform/
│   ├── main.tf           # EC2, Security Group, Elastic IP, SNS, CloudWatch Alarms
│   ├── variables.tf      # All variables
│   ├── outputs.tf        # IP, instance ID, SSH command
│   └── terraform.tfvars  # Your values (gitignored)
├── ansible/
│   ├── playbook.yml      # Main playbook
│   └── roles/
│       ├── common/       # AWS CLI, basic packages
│       └── cloudwatch/   # CloudWatch Agent install & config
├── run.sh                # One script to run everything
└── README.md
```

## Prerequisites

- AWS CLI configured (`aws configure`)
- Terraform installed
- Ansible installed
- SSH key pair at `~/.ssh/cicd-key`

## How To Use

### 1. Clone the repo
```bash
git clone https://github.com/aliumair9958/devops-automation
cd devops-automation
```

### 2. Create your tfvars
```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
# Edit terraform.tfvars with your email
```

### 3. Run everything
```bash
chmod +x run.sh
./run.sh
```

### 4. Confirm SNS email subscription
Check your email and click **Confirm Subscription** — CloudWatch alerts won't work until you do this.

### 5. Destroy when done
```bash
cd terraform
terraform destroy -auto-approve
```

## CloudWatch Metrics Collected

| Metric | Interval |
|--------|----------|
| CPU Usage | 60s |
| Disk Used % | 60s |
| RAM Used % | 60s |
| Swap Used % | 60s |
| Syslog | Streaming |
| Auth Log | Streaming |

## Alerts

| Alert | Threshold | Channel |
|-------|-----------|---------|
| High CPU | > 70% | Email via SNS |
| High Disk | > 80% | Email via SNS |

## How This Connects With My Other Projects

| Project | Role |
|---------|------|
| [Terraform AWS Infra](https://github.com/aliumair9958/terraform-aws-infra) | Base Terraform patterns used here |
| [CI/CD Pipeline](https://github.com/aliumair9958/cicd-portfolio) | App deployed on this infrastructure |
| [Monitoring Stack](https://github.com/aliumair9958/monitoring-stack) | Prometheus/Grafana complements CloudWatch |

## Author

**Umair Ali** — DevOps Engineer
- GitHub: [github.com/aliumair9958](https://github.com/aliumair9958)
- LinkedIn: [linkedin.com/in/iumairali](https://linkedin.com/in/iumairali)