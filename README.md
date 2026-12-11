# AWS DevSecOps Infrastructure with Terraform

> **Complete, production-ready AWS infrastructure demonstrating security best practices, automated monitoring, and disaster recovery.**

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.0-623CE4?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazon-aws)](https://aws.amazon.com/)
[![License](https://img.shields.io/badge/License-Educational-green)](LICENSE)

---

## 🎯 Overview

This project demonstrates how to build a **secure, scalable, and monitored AWS infrastructure** using Terraform. Perfect for learning DevOps, preparing for AWS certifications, job interviews, or as a reference architecture for production systems.

### What You'll Build

- **Multi-AZ VPC** with public and private subnets
- **EC2 instances** with IMDSv2 and EBS encryption
- **Application Load Balancer** for high availability
- **Security hardening** (bastion host, security groups, IAM roles)
- **Automated monitoring** (CloudTrail, GuardDuty, CloudWatch)
- **Disaster recovery** (AWS Backup, isolated recovery VPC)
- **Secrets management** (AWS Secrets Manager)
- **CI/CD integration** (GitHub OIDC for secure deployments)

---

## 🚀 Quick Start

### Prerequisites

- AWS account with admin access
- [AWS CLI v2](https://aws.amazon.com/cli/) installed and configured
- [Terraform >= 1.0](https://www.terraform.io/downloads) installed
- EC2 key pair (or create during setup)
- Email address for notifications

### Deploy in 5 Minutes

```powershell
# 1. Navigate to terraform directory
cd terraform

# 2. Customize configuration
# Edit terraform.tfvars:
# - Set your EC2 key pair name
# - Set your email for SNS alerts
# - Optionally restrict SSH to your IP

# 3. Initialize and deploy
terraform init
terraform validate
terraform plan
terraform apply  # Type 'yes' when prompted

# 4. Wait 10-15 minutes for completion

# 5. Access your application
terraform output application_url
```

**📖 Detailed Guide**: See [QUICK_START.md](QUICK_START.md)

---

## 📁 Project Structure

```
devsecops_project/
├── terraform/                  # Terraform infrastructure code
│   ├── main.tf                # Main orchestration
│   ├── variables.tf           # Variable definitions
│   ├── terraform.tfvars       # Variable values (customize this!)
│   ├── outputs.tf             # Output definitions
│   ├── README.md              # Detailed Terraform docs
│   └── modules/               # Modular infrastructure
│       ├── networking/        # VPC, subnets, NAT
│       ├── security_groups/   # Firewall rules
│       ├── iam/               # IAM roles & policies
│       ├── compute/           # EC2 instances
│       ├── alb/               # Load balancer
│       ├── secrets/           # Secrets Manager
│       ├── monitoring/        # CloudTrail, GuardDuty, CloudWatch
│       ├── backup/            # AWS Backup & DR
│       └── oidc/              # GitHub OIDC
│
├── QUICK_START.md             # 5-minute deployment guide
├── TUTORIAL_GUIDE.md          # Complete video tutorial (10 chapters)
├── TROUBLESHOOTING.md         # Common issues & solutions
├── SECURITY_CHECKLIST.md      # Security best practices
├── PROJECT_SUMMARY.md         # Detailed project overview
└── README.md                  # This file
```

---

## 📚 Documentation

| Document | Purpose | Audience |
|----------|---------|----------|
| **[QUICK_START.md](QUICK_START.md)** | Deploy infrastructure in 5 minutes | Beginners, Quick Setup |
| **[TUTORIAL_GUIDE.md](TUTORIAL_GUIDE.md)** | Complete video tutorial script (10 chapters) | Learners, Instructors |
| **[terraform/README.md](terraform/README.md)** | Detailed Terraform usage guide | Developers, DevOps |
| **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)** | Solutions to common problems | Support, Debugging |
| **[SECURITY_CHECKLIST.md](SECURITY_CHECKLIST.md)** | Security best practices | Security, Compliance |
| **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** | High-level architecture overview | Managers, Stakeholders |

---

## 🏗️ Architecture

```
                          Internet
                             ┃
                    ┏━━━━━━━━┻━━━━━━━━┓
                    ┃                 ┃
              [Public Subnet]   [Public Subnet]
                    ┃                 ┃
            ┏━━━━━━━╋━━━━━━━━┓       ┃
            ┃       ┃        ┃       ┃
        [Bastion] [ALB]  [NAT GW]    ┃
            ┃       ┃        ┃       ┃
            ┗━━━━━━━┻━━━━━━━━┻━━━━━━━┫
                    ┃                 ┃
            [Private Subnet]  [Private Subnet]
                    ┃                 ┃
              [App Server 1]    [App Server 2]

Security & Monitoring:
├── CloudTrail      → API logging
├── GuardDuty       → Threat detection
├── CloudWatch      → Metrics & alarms
├── AWS Backup      → Daily backups
└── Secrets Manager → Credential storage
```

---

## ✨ Key Features

### 🔐 Security Hardening
- ✅ **IMDSv2** enforced on all EC2 instances
- ✅ **EBS encryption** at rest
- ✅ **Bastion host** pattern for SSH access
- ✅ **Private subnets** for application servers
- ✅ **Security groups** with least privilege
- ✅ **IAM roles** with minimal permissions
- ✅ **Secrets Manager** for sensitive data
- ✅ **No hardcoded credentials** anywhere

### 📊 Monitoring & Alerting
- ✅ **CloudTrail** for API activity logging
- ✅ **GuardDuty** for threat detection
- ✅ **CloudWatch Logs** for application logs
- ✅ **CloudWatch Alarms** for critical metrics
- ✅ **SNS notifications** via email
- ✅ **VPC Flow Logs** for network analysis

### 💾 Backup & Disaster Recovery
- ✅ **Automated daily backups** via AWS Backup
- ✅ **30-day retention** policy
- ✅ **S3 versioning** and lifecycle management
- ✅ **Isolated recovery VPC** for testing restores
- ✅ **Tag-based** backup selection

### 🚀 High Availability
- ✅ **Multi-AZ** deployment across availability zones
- ✅ **Application Load Balancer** for traffic distribution
- ✅ **Health checks** for automatic failover
- ✅ **Auto-recovery** configuration

### 🔄 DevOps Best Practices
- ✅ **Infrastructure as Code** with Terraform
- ✅ **Modular architecture** for reusability
- ✅ **Version control** ready (.gitignore included)
- ✅ **GitHub OIDC** for CI/CD integration
- ✅ **Comprehensive documentation**

---

## 💰 Cost Estimate

**Monthly Cost (us-east-1 region)**:

| Service | Configuration | Cost/Month |
|---------|--------------|------------|
| NAT Gateway | 1x standard | ~$32 |
| EC2 | 3x t3.micro (bastion + 2 apps) | ~$30 |
| Application Load Balancer | Standard ALB | ~$22 |
| EBS Volumes | 3x 20GB gp3 | ~$6 |
| CloudTrail | Standard logging | ~$2 |
| GuardDuty | Threat detection | ~$4 |
| S3 | Logs and backups | ~$1-2 |
| Data Transfer | Outbound | ~$5-10 |
| **Total** | | **~$105/month** |

**💡 Cost Optimization Tips**:
- Set `single_nat_gateway = true` → Save $32/month
- Reduce to 1 app instance → Save $15/month
- Stop instances when not in use → Save ~$1/hour
- Disable GuardDuty in dev → Save $4/month

---

## 🧪 Testing & Validation

### Infrastructure Tests

```powershell
# Security scanning
pip install checkov
checkov -d terraform/

# Terraform validation
terraform fmt -check -recursive
terraform validate
```

### Application Tests

```powershell
# Get application URL
$alb_dns = terraform output -raw alb_dns_name

# HTTP test
Invoke-WebRequest -Uri "http://$alb_dns"

# Load balancing test
1..5 | ForEach-Object { curl "http://$alb_dns" }

# Health check
curl "http://$alb_dns/health"
```

### SSH Access

```powershell
# Connect to bastion
$bastion_ip = terraform output -raw bastion_public_ip
ssh -i ~/.ssh/your-key.pem ubuntu@$bastion_ip

# Connect to app server via bastion
ssh -i ~/.ssh/your-key.pem -J ubuntu@$bastion_ip ubuntu@<app-private-ip>
```

---

## 🎓 What You'll Learn

### AWS Services
- VPC, Subnets, Internet Gateway, NAT Gateway
- EC2 (instances, AMIs, user data, IMDSv2)
- Application Load Balancer & Target Groups
- Security Groups & Network ACLs
- IAM (roles, policies, instance profiles)
- CloudTrail, CloudWatch, GuardDuty
- AWS Backup & disaster recovery
- Secrets Manager
- S3 (encryption, versioning, lifecycle)

### Terraform Skills
- Project structure & modules
- Variable management
- State management
- Output definitions
- Provider configuration
- Resource dependencies
- Count & for_each loops
- Data sources

### DevOps Practices
- Infrastructure as Code
- Security hardening
- Monitoring & alerting
- Disaster recovery
- CI/CD integration
- Documentation
- Cost optimization

---

## 🛠️ Common Operations

### View Infrastructure

```powershell
# List all resources
terraform state list

# Show resource details
terraform state show module.compute.aws_instance.app[0]

# View outputs
terraform output
```

### Update Infrastructure

```powershell
# Modify terraform.tfvars or module files
# Then:
terraform plan
terraform apply
```

### Destroy Infrastructure

```powershell
# ⚠️ WARNING: This deletes everything!
terraform plan -destroy  # Review first
terraform destroy        # Then destroy
```

### Backup State

```powershell
# Local backup
Copy-Item terraform.tfstate terraform.tfstate.backup

# For S3 backend, versioning is automatic
```

---

## 📺 Video Tutorial

A complete **10-chapter video tutorial guide** is included in [TUTORIAL_GUIDE.md](TUTORIAL_GUIDE.md):

1. **AWS Account and Prerequisites** (15 min)
2. **Terraform Project Setup** (20 min)
3. **VPC and Networking** (25 min)
4. **EC2 Instance Creation** (30 min)
5. **Security Configuration** (25 min)
6. **Application Load Balancer** (20 min)
7. **Monitoring and Security** (30 min)
8. **Backup and Disaster Recovery** (35 min)
9. **GitHub OIDC** (15 min)
10. **Terraform Execution** (25 min)

**Total Duration**: ~4 hours

---

## 🔒 Security Compliance

This infrastructure follows:

- ✅ **AWS Well-Architected Framework**
- ✅ **CIS AWS Foundations Benchmark**
- ✅ **Security best practices**:
  - Least privilege access
  - Defense in depth
  - Data encryption (at rest and in transit)
  - Comprehensive logging
  - Automated backups

See [SECURITY_CHECKLIST.md](SECURITY_CHECKLIST.md) for details.

---

## 🤝 Contributing

Contributions welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Test changes thoroughly
4. Run `terraform fmt` and `terraform validate`
5. Update documentation
6. Submit a pull request

---

## 🆘 Support

### Having Issues?

1. Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
2. Review [QUICK_START.md](QUICK_START.md)
3. Enable Terraform debug logging: `$env:TF_LOG="DEBUG"`
4. Check AWS Service Health Dashboard
5. Create a GitHub issue

### Community Resources

- [Terraform AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Documentation](https://docs.aws.amazon.com/)
- [Terraform Forums](https://discuss.hashicorp.com/)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/terraform)

---

## 📋 Requirements

### Local Environment
- **Operating System**: Windows 10+, macOS, or Linux
- **Shell**: PowerShell 5.1+ (Windows) or Bash (Linux/Mac)
- **Terraform**: Version 1.0 or higher
- **AWS CLI**: Version 2.x
- **Internet**: For downloading providers and accessing AWS

### AWS Account
- Admin access (for learning)
- Appropriate IAM permissions (for production)
- Service limits: Check EC2, VPC quotas
- Budget alerts recommended

---

## 🏆 Use Cases

Perfect for:

- 🎓 **Learning** AWS and Terraform
- 💼 **Job interviews** and portfolios
- 🏢 **Enterprise** reference architecture
- 🔬 **Proof of concepts** and demos
- 📚 **Training** and workshops
- 🚀 **Production** infrastructure (with customization)

---

## 📜 License

This project is provided for **educational purposes**.

**Disclaimer**: This creates real AWS resources that incur costs. Always review and understand the code before deploying. The authors are not responsible for any charges incurred.

---

## 🙏 Acknowledgments

Built with:
- [Terraform](https://www.terraform.io/) by HashiCorp
- [AWS](https://aws.amazon.com/) cloud services
- Best practices from AWS Well-Architected Framework
- Community feedback and contributions

---

## 🎯 Next Steps

Ready to get started?

1. **Quick Deploy**: Read [QUICK_START.md](QUICK_START.md) → Deploy in 25 minutes
2. **Learn Deeply**: Follow [TUTORIAL_GUIDE.md](TUTORIAL_GUIDE.md) → 4-hour tutorial
3. **Customize**: Review [terraform/README.md](terraform/README.md) → Modify infrastructure
4. **Secure**: Check [SECURITY_CHECKLIST.md](SECURITY_CHECKLIST.md) → Harden security

---

## 📧 Contact

For questions, issues, or feedback:
- Create a GitHub issue
- Check documentation files
- Review troubleshooting guide

---

<div align="center">

**⭐ Star this repository if you find it helpful!**

Made with ❤️ for the DevOps community

</div>
