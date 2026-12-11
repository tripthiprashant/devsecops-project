# CI/CD Setup and Troubleshooting Guide

## 🎯 Overview

This project uses GitHub Actions for complete CI/CD automation including:
- Security scanning (Checkov)
- Docker image building
- Terraform infrastructure deployment
- Ansible configuration management

## 📋 Prerequisites

### GitHub Secrets Required

Configure these secrets in your GitHub repository (Settings → Secrets and variables → Actions):

| Secret Name | Description | Example |
|------------|-------------|---------|
| `AWS_ROLE_ARN` | IAM role ARN for OIDC authentication | `arn:aws:iam::123456789012:role/github-actions-role` |
| `EC2_KEY_NAME` | EC2 key pair name | `devsecops-key` |
| `SNS_EMAIL` | Email for CloudWatch notifications | `your-email@example.com` |
| `ALLOWED_SSH_CIDR` | Your IP address for SSH | `1.2.3.4/32` |
| `SSH_PRIVATE_KEY` | SSH private key content | Contents of `~/.ssh/devsecops-key.pem` |

### Setup AWS OIDC Provider

1. Create OIDC provider in AWS IAM:
```bash
# Using Terraform (included in this project)
cd terraform
terraform apply -target=module.oidc
```

2. Or manually in AWS Console:
   - IAM → Identity providers → Add provider
   - Provider type: OpenID Connect
   - Provider URL: `https://token.actions.githubusercontent.com`
   - Audience: `sts.amazonaws.com`

3. Create IAM role with trust policy:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::YOUR_ACCOUNT:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:YOUR_GITHUB_ORG/YOUR_REPO:*"
        }
      }
    }
  ]
}
```

## 🔄 Workflows

### 1. Checkov Security Scan (`checkov.yml`)

**Triggers:**
- Push to `main` or `develop` branches
- Pull requests
- Manual dispatch

**What it does:**
- Scans Terraform code for security issues
- Generates JSON and CLI reports
- Comments on PRs with results
- Fails if >50 critical issues found

**Usage:**
```bash
# Manual trigger
gh workflow run checkov.yml
```

### 2. Docker CI (`docker-ci.yml`)

**Triggers:**
- Push to `main` or `develop`
- Pull requests
- Changes in `flask-devsecops-three-apps/`

**What it does:**
- Builds Docker images for all 3 services
- Tests container startup
- Tests health endpoints
- Pushes to GitHub Container Registry
- Scans with Trivy for vulnerabilities

**Usage:**
```bash
# Manual trigger
gh workflow run docker-ci.yml
```

### 3. Terraform CI (`terraform-ci.yml`)

**Triggers:**
- Manual dispatch only

**Inputs:**
- `action`: plan, apply, or destroy
- `confirm_destroy`: Type "DESTROY" to confirm

**What it does:**
- Authenticates to AWS via OIDC
- Runs Terraform init/validate
- Plans or applies infrastructure
- Requires confirmation for destroy

**Usage:**
```bash
# Plan infrastructure
gh workflow run terraform-ci.yml -f action=plan

# Apply infrastructure
gh workflow run terraform-ci.yml -f action=apply

# Destroy (with confirmation)
gh workflow run terraform-ci.yml -f action=destroy -f confirm_destroy=DESTROY
```

### 4. Full Deployment (`full-deployment.yml`)

**Complete end-to-end deployment pipeline**

**Triggers:**
- Manual dispatch only

**Inputs:**
- `terraform_action`: plan, apply, or destroy
- `deploy_application`: Deploy app after infrastructure
- `confirm_destroy`: Confirmation for destroy

**What it does:**
1. Security scanning with Checkov
2. Terraform infrastructure deployment
3. Docker image building and pushing
4. Ansible configuration and deployment
5. Health check verification
6. Deployment summary

**Usage:**
```bash
# Full deployment
gh workflow run full-deployment.yml \
  -f terraform_action=apply \
  -f deploy_application=true

# Infrastructure only
gh workflow run full-deployment.yml \
  -f terraform_action=apply \
  -f deploy_application=false
```

## 🐛 Common Issues and Solutions

### Issue 1: AWS Authentication Failed

**Error:**
```
Error: Could not assume role with OIDC
```

**Solutions:**

1. **Check OIDC provider is configured**:
```bash
aws iam list-open-id-connect-providers
```

2. **Verify IAM role trust policy**:
   - Must include your GitHub org/repo
   - Must reference correct OIDC provider ARN

3. **Check GitHub Actions permissions**:
   - Repository Settings → Actions → General
   - Workflow permissions: Read and write

4. **Verify role ARN secret**:
   - GitHub Settings → Secrets
   - `AWS_ROLE_ARN` must match IAM role

### Issue 2: Terraform Backend Lock

**Error:**
```
Error acquiring the state lock
```

**Solutions:**

1. **Wait for concurrent run to finish**:
   - Only one Terraform operation at a time

2. **Force unlock (caution!)**:
```bash
cd terraform
terraform force-unlock <LOCK_ID>
```

3. **Check DynamoDB lock table**:
```bash
aws dynamodb scan --table-name terraform-state-lock
```

### Issue 3: Ansible Connectivity Failed

**Error:**
```
Failed to connect to the host via ssh
```

**Solutions:**

1. **Check SSH key secret**:
   - `SSH_PRIVATE_KEY` must contain complete key
   - Include `-----BEGIN/END` lines
   - No extra whitespace

2. **Verify bastion is accessible**:
```bash
# From GitHub Actions runner
ssh -i ~/.ssh/devsecops-key.pem ubuntu@<bastion-ip>
```

3. **Check security groups**:
   - Bastion SG allows SSH from GitHub Actions IPs
   - App SG allows SSH from bastion

4. **Wait for instances to initialize**:
   - User data scripts take 2-3 minutes

### Issue 4: Docker Health Checks Failing

**Error:**
```
Health check failed after 12 attempts
```

**Solutions:**

1. **Check container logs**:
```bash
docker compose logs
```

2. **Verify port availability**:
```bash
netstat -tuln | grep 500[1-3]
```

3. **Check application code**:
   - Ensure `/health` endpoint exists
   - Returns HTTP 200

4. **Increase timeout**:
   - Edit workflow: `retries: 20` instead of 12

### Issue 5: Docker Build Failed

**Error:**
```
Error response from daemon: No such file or directory
```

**Solutions:**

1. **Check Dockerfile exists**:
```bash
ls flask-devsecops-three-apps/*/Dockerfile
```

2. **Verify file paths in Dockerfile**:
   - Use relative paths
   - Check COPY/ADD commands

3. **Check build context**:
   - Workflow uses correct `context` path

### Issue 6: Module Not Found in Terraform

**Error:**
```
Module not installed
```

**Solutions:**

1. **Run init after module changes**:
```bash
terraform init -upgrade
```

2. **Check module source paths**:
   - Relative paths: `./modules/networking`
   - No typos in module names

3. **Clear cache and re-init**:
```bash
rm -rf .terraform
terraform init
```

### Issue 7: Permission Denied Errors

**Error:**
```
You are not authorized to perform this operation
```

**Solutions:**

1. **Check IAM role permissions**:
   - Role must have necessary AWS permissions
   - EC2, VPC, IAM, CloudTrail, etc.

2. **Service quotas**:
```bash
# Check EC2 limits
aws service-quotas list-service-quotas --service-code ec2
```

3. **Regional capacity**:
   - Try different availability zones
   - Try different instance types

## 📊 Monitoring Pipeline Runs

### GitHub Actions UI

1. Go to repository → Actions tab
2. Select workflow on left
3. Click on specific run
4. View job details and logs

### CLI Monitoring

```bash
# List recent runs
gh run list --workflow=full-deployment.yml

# View specific run
gh run view <run-id>

# Watch live
gh run watch <run-id>

# Download artifacts
gh run download <run-id>
```

## 🧪 Testing Locally

### Test Terraform

```bash
cd terraform
terraform init
terraform validate
terraform plan
```

### Test Ansible

```bash
cd ansible

# Update inventory
./update-inventory.sh  # or .ps1 on Windows

# Test connectivity
ansible all -i inventory/hosts.ini -m ping

# Run playbook with check mode
ansible-playbook -i inventory/hosts.ini playbooks/prepare_servers.yml --check
```

### Test Docker

```bash
cd flask-devsecops-three-apps

# Build all services
docker compose build

# Start services
docker compose up -d

# Check logs
docker compose logs

# Test health endpoints
curl http://localhost:5001/health
curl http://localhost:5002/health
curl http://localhost:5003/health
```

## 📝 Best Practices

### 1. Branch Protection

- Require pull request reviews
- Require status checks to pass
- Run Checkov on all PRs

### 2. Secret Management

- Rotate secrets regularly
- Use different secrets per environment
- Never commit secrets to Git

### 3. Infrastructure Updates

- Always run `plan` before `apply`
- Review plan output carefully
- Use destroy confirmation

### 4. Deployment Strategy

1. Deploy to dev environment first
2. Test thoroughly
3. Deploy to staging
4. Deploy to production with approval

### 5. Rollback Procedure

```bash
# Revert to previous Docker images
docker compose pull <previous-tag>
docker compose up -d

# Revert Terraform changes
terraform plan -var-file=previous.tfvars
terraform apply
```

## 🔐 Security Checklist

Before deploying:

- [ ] AWS OIDC provider configured
- [ ] IAM roles have least privilege
- [ ] Secrets configured in GitHub
- [ ] SSH keys secured (not in repo)
- [ ] Checkov scan passes
- [ ] Trivy scan reviewed
- [ ] Network security groups restricted
- [ ] CloudTrail enabled
- [ ] GuardDuty enabled
- [ ] Backup plan active

## 📚 Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Ansible Documentation](https://docs.ansible.com/)
- [Docker Documentation](https://docs.docker.com/)

## 🆘 Getting Help

1. Check workflow logs in GitHub Actions
2. Review this troubleshooting guide
3. Check [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)
4. Create GitHub issue with:
   - Workflow run link
   - Error messages
   - Steps to reproduce
