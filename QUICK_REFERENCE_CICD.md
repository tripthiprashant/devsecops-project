# CI/CD Quick Reference Card

## 🚀 Quick Commands

### GitHub Workflows

```bash
# List all workflows
gh workflow list

# Run Checkov security scan
gh workflow run checkov.yml

# Run Docker build
gh workflow run docker-ci.yml

# Plan Terraform infrastructure
gh workflow run terraform-ci.yml -f action=plan

# Apply Terraform infrastructure
gh workflow run terraform-ci.yml -f action=apply

# Full deployment (Infrastructure + Application)
gh workflow run full-deployment.yml \
  -f terraform_action=apply \
  -f deploy_application=true

# Destroy infrastructure (with confirmation)
gh workflow run terraform-ci.yml \
  -f action=destroy \
  -f confirm_destroy=DESTROY
```

### Local Ansible

```bash
# Update inventory from Terraform
cd ansible
./update-inventory.sh  # Linux/Mac
.\update-inventory.ps1  # Windows

# Test connectivity
ansible all -i inventory/hosts.ini -m ping

# Prepare servers (install Docker, etc.)
ansible-playbook -i inventory/hosts.ini playbooks/prepare_servers.yml

# Deploy application
ansible-playbook -i inventory/hosts.ini playbooks/deploy_application.yml

# Check mode (dry run)
ansible-playbook -i inventory/hosts.ini playbooks/deploy_application.yml --check

# Verbose output
ansible-playbook -i inventory/hosts.ini playbooks/deploy_application.yml -vvv
```

### Local Terraform

```bash
cd terraform

# Format code
terraform fmt -recursive

# Validate
terraform validate

# Plan
terraform plan

# Apply
terraform apply

# Show outputs
terraform output

# Destroy
terraform destroy
```

### Local Docker

```bash
cd flask-devsecops-three-apps

# Build all services
docker compose build

# Start services
docker compose up -d

# View logs
docker compose logs -f

# Stop services
docker compose down

# Check status
docker compose ps

# Test health endpoints
curl http://localhost:5001/health  # User Service
curl http://localhost:5002/health  # Product Service
curl http://localhost:5003/health  # Order Service
```

## 🔐 GitHub Secrets Setup

```bash
# Using GitHub CLI
gh secret set AWS_ROLE_ARN --body "arn:aws:iam::123456789:role/github-actions"
gh secret set EC2_KEY_NAME --body "devsecops-key"
gh secret set SNS_EMAIL --body "your-email@example.com"
gh secret set ALLOWED_SSH_CIDR --body "1.2.3.4/32"
gh secret set SSH_PRIVATE_KEY < ~/.ssh/devsecops-key.pem

# View secrets (names only)
gh secret list
```

## 🧪 Testing & Debugging

### Test Workflow Locally

```bash
# Install act (GitHub Actions runner)
# https://github.com/nektos/act

# Test checkov workflow
act -j checkov-scan

# Test terraform workflow
act workflow_dispatch -j terraform
```

### Debug Ansible

```bash
# Test SSH connectivity
ssh -i ~/.ssh/devsecops-key.pem ubuntu@<bastion-ip>

# Test SSH jump
ssh -i ~/.ssh/devsecops-key.pem \
  -J ubuntu@<bastion-ip> \
  ubuntu@<app-private-ip>

# Verbose Ansible
ansible-playbook playbooks/deploy_application.yml -vvvv

# Gather facts
ansible all -i inventory/hosts.ini -m setup
```

### Debug Docker

```bash
# View container logs
docker compose logs user-service
docker compose logs product-service
docker compose logs order-service

# Execute in container
docker compose exec user-service /bin/bash

# Check networks
docker network ls

# Check volumes
docker volume ls
```

## 📊 Monitoring

### GitHub Actions

```bash
# Watch workflow run
gh run watch

# View latest run
gh run view

# Download artifacts
gh run download <run-id>

# List runs
gh run list --workflow=full-deployment.yml
```

### Infrastructure

```bash
# AWS CLI
aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,State.Name,PrivateIpAddress]'
aws elbv2 describe-target-health --target-group-arn <arn>
aws cloudtrail lookup-events --max-results 10

# Terraform
terraform show
terraform state list
terraform output
```

### Application

```bash
# Check ALB health
ALB_DNS=$(terraform output -raw alb_dns_name)
curl http://$ALB_DNS/health

# SSH to instance and check
ssh bastion
ssh app-1
docker compose ps
docker compose logs
```

## 🐛 Common Fixes

### Fix 1: Workflow Failed to Authenticate

```bash
# Check OIDC provider
aws iam list-open-id-connect-providers

# Check IAM role
aws iam get-role --role-name github-actions-role

# Update role trust policy
aws iam update-assume-role-policy \
  --role-name github-actions-role \
  --policy-document file://trust-policy.json
```

### Fix 2: Ansible Can't Connect

```bash
# Update inventory
cd ansible
./update-inventory.sh

# Check SSH config
cat ~/.ssh/config

# Test bastion
ssh bastion hostname

# Test app server
ssh -J bastion ubuntu@<app-ip> hostname
```

### Fix 3: Docker Health Check Failed

```bash
# SSH to instance
ssh bastion
ssh app-1

# Check containers
docker compose ps

# View logs
docker compose logs

# Restart containers
docker compose restart

# Rebuild and restart
docker compose up -d --build
```

### Fix 4: Terraform State Locked

```bash
# List locks
aws dynamodb scan --table-name terraform-state-lock

# Force unlock
cd terraform
terraform force-unlock <lock-id>
```

## 📋 Checklists

### Pre-Deployment Checklist

- [ ] AWS OIDC provider configured
- [ ] GitHub secrets configured
- [ ] SSH key created and uploaded
- [ ] terraform.tfvars customized
- [ ] Checkov scan passed
- [ ] Terraform plan reviewed

### Post-Deployment Checklist

- [ ] Infrastructure created successfully
- [ ] Bastion host accessible
- [ ] App servers reachable via bastion
- [ ] Docker containers running
- [ ] Health endpoints responding
- [ ] ALB showing healthy targets
- [ ] Application accessible via ALB
- [ ] CloudWatch alarms configured
- [ ] SNS email subscription confirmed
- [ ] Backups scheduled

### Pre-Destroy Checklist

- [ ] Backup important data
- [ ] Export Terraform state
- [ ] Document current configuration
- [ ] Confirm with team
- [ ] Type "DESTROY" to confirm

## 🔗 Useful Links

- [GitHub Actions Docs](https://docs.github.com/actions)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws)
- [Ansible Docs](https://docs.ansible.com)
- [Docker Compose Docs](https://docs.docker.com/compose)

## 📞 Getting Help

1. Check workflow logs: `gh run view <run-id>`
2. Review CI_CD_SETUP.md
3. Check TROUBLESHOOTING.md
4. Enable debug logging: `gh run rerun <run-id> --debug`
5. Create issue with error details

---

**Keep this card handy for quick reference!**
