# AWS DevSecOps Infrastructure - Project Summary

## 📋 Project Overview

This project provides a **complete, production-ready AWS infrastructure** built with Terraform, implementing security best practices, automated monitoring, and disaster recovery capabilities.

---

## 🎯 Project Objectives

✅ **Infrastructure as Code**: Complete Terraform implementation with modular architecture  
✅ **Security Hardening**: IMDSv2, encrypted EBS, Secrets Manager, security groups  
✅ **Monitoring & Alerting**: CloudTrail, GuardDuty, CloudWatch alarms, SNS notifications  
✅ **Disaster Recovery**: AWS Backup with automated scheduling and isolated recovery VPC  
✅ **High Availability**: Multi-AZ deployment with Application Load Balancer  
✅ **CI/CD Integration**: GitHub OIDC for secure deployments without long-term credentials  

---

## 🏗️ Architecture Components

### **1. Networking Layer**
- **VPC**: 10.0.0.0/16 CIDR with DNS support
- **Public Subnets**: 2 subnets across 2 AZs (10.0.1.0/24, 10.0.2.0/24)
- **Private Subnets**: 2 subnets across 2 AZs (10.0.11.0/24, 10.0.12.0/24)
- **Internet Gateway**: Public internet access for public subnets
- **NAT Gateway**: Outbound internet for private subnets
- **Route Tables**: Separate routing for public and private subnets
- **VPC Flow Logs**: Network traffic monitoring

### **2. Compute Layer**
- **Bastion Host**: t3.micro in public subnet with Elastic IP
  - SSH access point with hardened configuration
  - IMDSv2 enforced
  - EBS encryption enabled
  
- **Application Servers**: 2x t3.micro in private subnets
  - Nginx web servers with custom application
  - No public IPs (accessible via bastion)
  - Distributed across availability zones
  - Tagged for automated backups

### **3. Load Balancing**
- **Application Load Balancer**: Public-facing, multi-AZ
- **Target Group**: Automated health checks
- **HTTP Listener**: Port 80 (can be extended to HTTPS)

### **4. Security Infrastructure**
- **Security Groups**:
  - Bastion SG: SSH from specified CIDR
  - App SG: HTTP from ALB, SSH from bastion
  - ALB SG: HTTP/HTTPS from internet
  
- **IAM Roles**:
  - EC2 role with SSM and CloudWatch permissions
  - Backup role with AWS Backup permissions
  - CloudTrail role for log delivery
  
- **Secrets Manager**:
  - Database credentials
  - API keys
  - Application configuration

### **5. Monitoring & Security**
- **CloudTrail**: Multi-region API logging to S3 and CloudWatch
- **GuardDuty**: Threat detection with S3 and malware protection
- **CloudWatch**:
  - Log groups for applications and CloudTrail
  - Alarms for CPU, instance health, ALB targets
  - 30-day log retention
- **SNS**: Email notifications for alarms and security events

### **6. Backup & Disaster Recovery**
- **AWS Backup**:
  - Daily automated backups at 2 AM UTC
  - 30-day retention period
  - Resource selection via tags
  
- **S3 Backup Bucket**:
  - Versioning enabled
  - Server-side encryption
  - Lifecycle policy (90 days → Glacier, delete after retention)
  
- **Recovery VPC**:
  - Isolated environment (10.100.0.0/16)
  - For restore testing without production impact

### **7. CI/CD Integration (Optional)**
- **GitHub OIDC Provider**: Federated authentication
- **IAM Role for GitHub Actions**: Temporary credentials
- **Sample Workflow**: Automated deployment example

---

## 📁 Project Structure

```
devsecops_project/
│
├── terraform/                    # Main Terraform directory
│   ├── versions.tf              # Provider version constraints
│   ├── provider.tf              # AWS provider configuration
│   ├── backend.tf               # S3 backend configuration (commented)
│   ├── variables.tf             # Variable definitions
│   ├── terraform.tfvars         # Variable values (customize this!)
│   ├── main.tf                  # Main orchestration
│   ├── outputs.tf               # Output definitions
│   ├── README.md                # Terraform documentation
│   ├── .gitignore               # Git exclusions
│   │
│   └── modules/                 # Terraform modules
│       ├── networking/          # VPC, subnets, NAT, routes
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       │
│       ├── security_groups/     # Security group rules
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       │
│       ├── iam/                 # IAM roles and policies
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       │
│       ├── compute/             # EC2 instances
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   ├── outputs.tf
│       │   ├── user-data-bastion.sh
│       │   └── user-data-app.sh
│       │
│       ├── alb/                 # Application Load Balancer
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       │
│       ├── secrets/             # AWS Secrets Manager
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       │
│       ├── monitoring/          # CloudTrail, CloudWatch, GuardDuty
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       │
│       ├── backup/              # AWS Backup and recovery VPC
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   └── outputs.tf
│       │
│       └── oidc/                # GitHub OIDC provider
│           ├── main.tf
│           ├── variables.tf
│           └── outputs.tf
│
├── TUTORIAL_GUIDE.md            # Complete video tutorial guide
├── TROUBLESHOOTING.md           # Common issues and solutions
├── SECURITY_CHECKLIST.md        # Security best practices checklist
└── PROJECT_SUMMARY.md           # This file
```

---

## 🚀 Quick Start Guide

### Prerequisites
1. AWS account with admin access
2. AWS CLI installed and configured
3. Terraform >= 1.0 installed
4. EC2 key pair created
5. Email address for SNS notifications

### Deployment Steps

```powershell
# 1. Clone or download project
cd devsecops_project/terraform

# 2. Customize configuration
# Edit terraform.tfvars:
# - Set your EC2 key pair name
# - Set your email for SNS
# - Optionally restrict SSH access to your IP

# 3. Initialize Terraform
terraform init

# 4. Format and validate
terraform fmt -recursive
terraform validate

# 5. Preview changes
terraform plan

# 6. Deploy infrastructure
terraform apply

# 7. Confirm SNS email subscription (check inbox)

# 8. Access application
terraform output application_url
# Open in browser

# 9. SSH to bastion (if needed)
$bastion_ip = terraform output -raw bastion_public_ip
ssh -i ~/.ssh/your-key.pem ubuntu@$bastion_ip
```

**Deployment time**: ~10-15 minutes

---

## 💰 Cost Breakdown

**Estimated Monthly Cost (us-east-1 region)**:

| Service | Configuration | Monthly Cost |
|---------|--------------|--------------|
| NAT Gateway (1) | Single NAT for cost optimization | ~$32 |
| EC2 (3 instances) | t3.micro (bastion + 2 apps) | ~$30 |
| Application Load Balancer | Standard ALB | ~$22 |
| EBS Volumes (3) | 20 GB gp3 each | ~$6 |
| Elastic IPs (2) | Bastion + NAT | ~$3.60 |
| CloudTrail | Standard logging | ~$2 |
| GuardDuty | Threat detection | ~$4 |
| S3 Storage | Logs and backups | ~$1-2 |
| Data Transfer | Outbound data | ~$5-10 |
| **TOTAL** | | **~$105/month** |

**Cost Optimization Tips**:
- Use `single_nat_gateway = true` for dev ($32 savings)
- Reduce to 1 app instance for testing ($15 savings)
- Disable GuardDuty in dev ($4 savings)
- Stop instances when not in use
- Delete unused Elastic IPs immediately

---

## 🔒 Security Features

### Infrastructure Security
✅ **Network Isolation**: Public/private subnet segregation  
✅ **Bastion Host Pattern**: Single, hardened entry point  
✅ **IMDSv2 Enforcement**: Protection against SSRF attacks  
✅ **EBS Encryption**: Data at rest encryption  
✅ **Security Groups**: Least privilege network access  
✅ **NAT Gateway**: No direct internet for applications  

### Identity & Access
✅ **IAM Roles**: No hardcoded credentials  
✅ **Least Privilege**: Minimal required permissions  
✅ **Secrets Manager**: Encrypted credential storage  
✅ **GitHub OIDC**: Temporary AWS credentials  

### Monitoring & Detection
✅ **CloudTrail**: Complete API activity logging  
✅ **GuardDuty**: AI-powered threat detection  
✅ **CloudWatch Alarms**: Real-time alerting  
✅ **VPC Flow Logs**: Network traffic analysis  
✅ **SNS Notifications**: Email alerts  

### Backup & Recovery
✅ **Automated Backups**: Daily AWS Backup  
✅ **Retention Policies**: 30-day backup retention  
✅ **Recovery Testing**: Isolated recovery VPC  
✅ **S3 Versioning**: Protection against deletion  

---

## 📊 Terraform Modules Details

### Module: Networking
**Purpose**: Create VPC, subnets, gateways, and routing  
**Resources**: 20+ resources including VPC, subnets, IGW, NAT, route tables, flow logs  
**Key Features**: Multi-AZ, VPC Flow Logs, flexible NAT configuration  

### Module: Security Groups
**Purpose**: Define firewall rules for all resources  
**Resources**: 3 security groups with 7+ rules  
**Key Features**: Least privilege, documented rules, bastion isolation  

### Module: IAM
**Purpose**: Create roles and policies with least privilege  
**Resources**: 3 IAM roles, 5+ policy attachments  
**Key Features**: SSM access, CloudWatch logging, Secrets Manager access  

### Module: Compute
**Purpose**: Launch and configure EC2 instances  
**Resources**: 3 EC2 instances, user data scripts  
**Key Features**: IMDSv2, EBS encryption, Elastic IP, automated setup  

### Module: ALB
**Purpose**: Configure load balancing and health checks  
**Resources**: ALB, target group, listener, attachments  
**Key Features**: Multi-AZ, health checks, automatic target registration  

### Module: Secrets
**Purpose**: Manage application secrets securely  
**Resources**: 3 secrets with encrypted values  
**Key Features**: Encryption at rest, recovery window, JSON format  

### Module: Monitoring
**Purpose**: Enable logging, monitoring, and threat detection  
**Resources**: CloudTrail, GuardDuty, CloudWatch (logs, alarms), SNS  
**Key Features**: Multi-region, S3 logging, email notifications  

### Module: Backup
**Purpose**: Automate backups and disaster recovery  
**Resources**: Backup vault, plan, S3 bucket, recovery VPC  
**Key Features**: Tag-based selection, lifecycle policies, isolated recovery  

### Module: OIDC (Optional)
**Purpose**: Enable GitHub Actions AWS authentication  
**Resources**: OIDC provider, IAM role, policies  
**Key Features**: Repository-scoped, temporary credentials  

---

## 🧪 Testing & Verification

### Infrastructure Tests
```powershell
# Format check
terraform fmt -check -recursive

# Validation
terraform validate

# Security scanning
checkov -d terraform/

# Plan review
terraform plan | Out-File plan.txt
```

### Application Tests
```powershell
# Get ALB DNS
$alb_dns = terraform output -raw alb_dns_name

# HTTP request test
Invoke-WebRequest -Uri "http://$alb_dns"

# Health check test
Invoke-WebRequest -Uri "http://$alb_dns/health"

# Load test (5 requests)
1..5 | ForEach-Object { Invoke-WebRequest -Uri "http://$alb_dns" }
```

### SSH Access Tests
```powershell
# Bastion SSH
ssh -i ~/.ssh/key.pem ubuntu@<bastion-ip>

# App SSH via bastion
ssh -i ~/.ssh/key.pem -J ubuntu@<bastion-ip> ubuntu@<app-ip>
```

---

## 📚 Documentation Files

| File | Purpose | Audience |
|------|---------|----------|
| **terraform/README.md** | Terraform usage guide | Developers, DevOps |
| **TUTORIAL_GUIDE.md** | Complete video tutorial script | Learners, Instructors |
| **TROUBLESHOOTING.md** | Common issues and solutions | Developers, Support |
| **SECURITY_CHECKLIST.md** | Security best practices | Security, Compliance |
| **PROJECT_SUMMARY.md** | High-level overview | Managers, Stakeholders |

---

## 🎓 Learning Objectives Covered

### Infrastructure as Code
- [x] Terraform project structure
- [x] Module development and reusability
- [x] Variable management
- [x] State management
- [x] Output definitions
- [x] Provider configuration

### AWS Services
- [x] VPC networking (subnets, routing, gateways)
- [x] EC2 compute (AMIs, instance types, user data)
- [x] Application Load Balancer (target groups, health checks)
- [x] IAM (roles, policies, instance profiles)
- [x] Security Groups (ingress, egress rules)
- [x] Secrets Manager (secret storage and retrieval)
- [x] CloudTrail (API logging)
- [x] CloudWatch (logs, metrics, alarms)
- [x] GuardDuty (threat detection)
- [x] AWS Backup (backup plans, vaults)
- [x] S3 (encryption, versioning, lifecycle)

### Security
- [x] Network segmentation
- [x] Bastion host pattern
- [x] IMDSv2 enforcement
- [x] EBS encryption
- [x] Secrets management
- [x] Least privilege IAM
- [x] Security monitoring
- [x] Threat detection

### DevOps Practices
- [x] Infrastructure as Code
- [x] Modular architecture
- [x] Version control
- [x] Automated backups
- [x] Disaster recovery
- [x] Monitoring and alerting
- [x] CI/CD integration (OIDC)

---

## 🔄 Maintenance and Updates

### Daily
- Monitor CloudWatch alarms
- Review GuardDuty findings
- Check backup job status

### Weekly
- Review CloudTrail logs for unusual activity
- Verify all instances healthy
- Check cost and usage reports

### Monthly
- Apply security patches to EC2 instances
- Review and rotate access keys
- Update AMIs to latest versions
- Review IAM permissions

### Quarterly
- Test disaster recovery procedures
- Security audit and compliance review
- Update Terraform modules
- Review and optimize costs

---

## 🚧 Future Enhancements

### Short-term
- [ ] Add HTTPS support with ACM certificate
- [ ] Implement Auto Scaling for applications
- [ ] Add AWS WAF for web application protection
- [ ] Configure CloudWatch Dashboards
- [ ] Add AWS Config for compliance monitoring

### Medium-term
- [ ] Multi-region deployment
- [ ] RDS database integration
- [ ] ElastiCache for session management
- [ ] AWS Systems Manager Patch Manager
- [ ] AWS Security Hub integration

### Long-term
- [ ] Kubernetes (EKS) migration
- [ ] Service mesh implementation
- [ ] Advanced monitoring with Prometheus/Grafana
- [ ] GitOps with ArgoCD or Flux
- [ ] Multi-account AWS Organizations setup

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Test changes thoroughly
4. Run `terraform fmt` and `terraform validate`
5. Update documentation
6. Submit pull request

---

## 📞 Support

### Questions or Issues?
1. Check **TROUBLESHOOTING.md** for common problems
2. Review **TUTORIAL_GUIDE.md** for step-by-step instructions
3. Search GitHub issues
4. Create new issue with:
   - Terraform version
   - Error messages
   - Steps to reproduce

### Community Resources
- [Terraform Documentation](https://www.terraform.io/docs)
- [AWS Documentation](https://docs.aws.amazon.com/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

---

## 📝 License

This project is provided for educational and demonstration purposes.

**Use at your own risk**. Always review and test infrastructure code before deploying to production.

---

## ✅ Project Status

**Status**: ✅ **Production-Ready** (with appropriate customization)

**Last Updated**: January 2024  
**Terraform Version**: >= 1.0  
**AWS Provider Version**: ~> 5.0  

**Tested On**:
- Windows 11 with PowerShell 7
- AWS Account (Free Tier Compatible for Testing)
- Terraform 1.6.0+

---

## 🎯 Key Takeaways

This project demonstrates:

1. **Professional Terraform Structure**: Modular, reusable, maintainable code
2. **AWS Best Practices**: Security, reliability, cost optimization
3. **DevSecOps Principles**: Security integrated throughout
4. **Automation**: Infrastructure as Code, automated backups, monitoring
5. **Documentation**: Comprehensive guides for every use case

Perfect for:
- Learning AWS and Terraform
- Building production infrastructure
- Demonstrating DevOps skills
- Job interviews and portfolios
- Enterprise reference architecture

---

## 🏆 Success Metrics

After completing this project, you will be able to:

✅ Build complete AWS infrastructure using Terraform  
✅ Implement security best practices  
✅ Configure automated monitoring and alerting  
✅ Set up disaster recovery procedures  
✅ Understand AWS networking concepts  
✅ Manage secrets securely  
✅ Integrate CI/CD pipelines  
✅ Troubleshoot common issues  
✅ Optimize costs  
✅ Pass AWS and Terraform interviews  

---

**🚀 Ready to build secure, scalable cloud infrastructure?**

Start with the **TUTORIAL_GUIDE.md** for step-by-step instructions!
