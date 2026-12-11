# Security Checklist - AWS DevSecOps Infrastructure

This checklist ensures your AWS infrastructure follows security best practices and compliance requirements.

---

## 🔒 Network Security

### VPC Configuration
- [ ] VPC Flow Logs enabled
- [ ] VPC CIDR range properly planned (no conflicts)
- [ ] DNS hostnames and resolution enabled
- [ ] Default security group has no inbound rules
- [ ] Default NACL properly configured

### Subnet Design
- [ ] Public subnets isolated from private subnets
- [ ] Private subnets have no direct internet access
- [ ] Subnets distributed across multiple Availability Zones
- [ ] Subnet CIDR ranges properly sized

### Internet Connectivity
- [ ] Internet Gateway attached only to public route table
- [ ] NAT Gateway deployed in public subnet
- [ ] NAT Gateway has Elastic IP
- [ ] Private route tables route via NAT Gateway only

### Security Groups
- [ ] Security groups follow least privilege principle
- [ ] No security group allows 0.0.0.0/0 on SSH (22) except bastion
- [ ] No security group allows 0.0.0.0/0 on RDP (3389)
- [ ] Security groups use specific CIDR ranges, not 0.0.0.0/0 when possible
- [ ] Security group rules have descriptions
- [ ] Application servers only accept traffic from ALB
- [ ] Bastion only accepts SSH from known IP ranges
- [ ] No unused security groups exist

---

## 🖥️ Compute Security

### EC2 Instances
- [ ] All instances use latest AMI with security patches
- [ ] IMDSv2 enforced (http_tokens = "required")
- [ ] No instances have public IPs except bastion
- [ ] Instance termination protection enabled for production
- [ ] Detailed monitoring enabled
- [ ] IAM roles attached (no hardcoded credentials)
- [ ] SSH key pairs properly managed
- [ ] User data scripts follow security best practices

### EBS Volumes
- [ ] All EBS volumes encrypted at rest
- [ ] Delete on termination enabled appropriately
- [ ] Volume type optimized (gp3 for cost/performance)
- [ ] Snapshots encrypted
- [ ] No unattached volumes exist

### Bastion Host
- [ ] Located in public subnet
- [ ] Has Elastic IP for consistent access
- [ ] Security group restricts SSH to known IPs
- [ ] SSH configuration hardened (no root login, no password auth)
- [ ] Session logging enabled
- [ ] Banner warning displayed
- [ ] Only used for SSH forwarding, not running applications

### Application Servers
- [ ] Located in private subnets only
- [ ] No public IP addresses
- [ ] Accessible only via bastion or SSM
- [ ] Security groups allow only necessary ports
- [ ] Regular security patching implemented

---

## 🔐 Identity and Access Management

### IAM Roles
- [ ] EC2 instances use IAM roles, not access keys
- [ ] IAM roles follow least privilege principle
- [ ] No overly permissive policies (avoid AdministratorAccess in production)
- [ ] Trust policies properly scoped
- [ ] Service roles have specific permissions
- [ ] Cross-account access properly configured

### IAM Policies
- [ ] Custom policies document purpose
- [ ] Policies use specific resources, not "*" when possible
- [ ] Policies use specific actions, not "*" when possible
- [ ] Condition keys used for additional restrictions
- [ ] No inline policies (use managed policies)

### Access Keys
- [ ] No hardcoded access keys in code
- [ ] No access keys in Terraform files
- [ ] Access keys rotated regularly
- [ ] Unused access keys deleted

### MFA
- [ ] MFA enabled on root account
- [ ] MFA enabled on IAM admin users
- [ ] MFA required for sensitive operations

---

## 🔑 Secrets Management

### AWS Secrets Manager
- [ ] Database credentials stored in Secrets Manager
- [ ] API keys stored in Secrets Manager
- [ ] Secrets encrypted at rest
- [ ] Applications retrieve secrets at runtime
- [ ] Secrets rotation configured where applicable
- [ ] Recovery window configured for accidental deletion

### Environment Variables
- [ ] No secrets in environment variables
- [ ] No secrets in user data scripts
- [ ] No secrets in Terraform outputs
- [ ] No secrets in CloudWatch logs

### Code Repository
- [ ] `.gitignore` excludes terraform.tfvars
- [ ] `.gitignore` excludes state files
- [ ] `.gitignore` excludes SSH keys
- [ ] No secrets committed to Git history

---

## 🌐 Load Balancer and DNS

### Application Load Balancer
- [ ] ALB in public subnets
- [ ] Security group allows HTTP (80) and HTTPS (443)
- [ ] HTTPS listener configured (production)
- [ ] SSL/TLS certificate from ACM (production)
- [ ] HTTP to HTTPS redirect enabled (production)
- [ ] SSL policy is recent (TLS 1.2 minimum)
- [ ] Access logs enabled
- [ ] Deletion protection enabled (production)

### Target Groups
- [ ] Health checks properly configured
- [ ] Deregistration delay appropriate
- [ ] Cross-zone load balancing enabled

---

## 📊 Monitoring and Logging

### CloudTrail
- [ ] CloudTrail enabled in all regions
- [ ] Multi-region trail configured
- [ ] Management events logged
- [ ] Data events logged for sensitive buckets
- [ ] Log file validation enabled
- [ ] Logs sent to CloudWatch Logs
- [ ] S3 bucket for logs has proper security
- [ ] S3 bucket versioning enabled
- [ ] S3 bucket lifecycle policy configured

### CloudWatch
- [ ] Log groups created for applications
- [ ] Log retention period configured (30+ days)
- [ ] Logs encrypted at rest
- [ ] Metric filters configured for security events
- [ ] Alarms configured for critical metrics:
  - [ ] High CPU utilization
  - [ ] Instance status check failures
  - [ ] ALB unhealthy targets
  - [ ] Unusual API calls
- [ ] SNS notifications configured
- [ ] SNS email subscriptions confirmed

### GuardDuty
- [ ] GuardDuty enabled
- [ ] S3 protection enabled
- [ ] Malware protection enabled
- [ ] Findings exported to Security Hub or SIEM
- [ ] Automated response configured for high severity findings

### VPC Flow Logs
- [ ] VPC Flow Logs enabled
- [ ] Logs sent to CloudWatch Logs or S3
- [ ] Retention period configured
- [ ] Logs analyzed regularly

---

## 🛡️ Threat Detection and Prevention

### GuardDuty Findings
- [ ] Regular review of GuardDuty findings
- [ ] Automated remediation for common threats
- [ ] High-severity findings investigated immediately

### Security Hub (Optional)
- [ ] Security Hub enabled
- [ ] AWS Foundational Security Best Practices standard enabled
- [ ] CIS AWS Foundations Benchmark enabled
- [ ] Findings reviewed regularly

### AWS WAF (Optional for Production)
- [ ] WAF configured on ALB
- [ ] Rate-based rules to prevent DDoS
- [ ] SQL injection prevention rules
- [ ] XSS prevention rules

---

## 💾 Backup and Disaster Recovery

### AWS Backup
- [ ] Backup vault created
- [ ] Backup plan configured with appropriate schedule
- [ ] Resources tagged for backup (Backup=true)
- [ ] Backup retention policy defined
- [ ] Backup vault access policy configured
- [ ] Backup vault lock enabled (production)
- [ ] Cross-region backup configured (production)

### S3 Backup Bucket
- [ ] Bucket versioning enabled
- [ ] Bucket encryption enabled (SSE-S3 or SSE-KMS)
- [ ] Bucket access logging enabled
- [ ] Public access blocked
- [ ] Lifecycle policy for old versions
- [ ] Cross-region replication (production)

### Recovery Testing
- [ ] Recovery procedures documented
- [ ] Regular restore tests performed
- [ ] Recovery VPC configured for isolated testing
- [ ] RTO and RPO defined and tested

---

## 🔄 CI/CD Security

### GitHub OIDC (if enabled)
- [ ] OIDC provider configured correctly
- [ ] IAM role trust policy scoped to specific repo
- [ ] IAM role has least privilege permissions
- [ ] No long-term AWS credentials in GitHub Secrets
- [ ] GitHub Actions workflows reviewed for security

### Deployment Pipeline
- [ ] Terraform plan reviewed before apply
- [ ] Checkov or similar security scanning in pipeline
- [ ] Approval required for production deployments
- [ ] State file stored securely (S3 with encryption)
- [ ] State locking enabled (DynamoDB)

---

## 📋 Compliance and Governance

### Tagging
- [ ] All resources tagged with:
  - [ ] Environment
  - [ ] Project
  - [ ] Owner
  - [ ] CostCenter
  - [ ] ManagedBy (Terraform)
- [ ] Backup tags applied where needed
- [ ] Compliance tags applied where needed

### Resource Naming
- [ ] Consistent naming convention used
- [ ] Names include project and environment
- [ ] Names are descriptive and meaningful

### Documentation
- [ ] Architecture diagram up to date
- [ ] README.md comprehensive
- [ ] Security procedures documented
- [ ] Disaster recovery procedures documented
- [ ] Runbooks created for common operations

---

## 🔧 Operational Security

### Patching
- [ ] Automated patching configured or scheduled
- [ ] Security patches applied within 7 days
- [ ] Critical patches applied within 24 hours
- [ ] Patch testing procedures in place

### Access Management
- [ ] SSH access logged
- [ ] SSM Session Manager preferred over direct SSH
- [ ] Regular access reviews performed
- [ ] Inactive users/keys removed

### Incident Response
- [ ] Incident response plan documented
- [ ] Contact information for security team maintained
- [ ] SNS alerts configured for security events
- [ ] Automated remediation where possible

---

## 🧪 Security Testing

### Regular Testing
- [ ] Terraform security scanning (Checkov)
- [ ] Vulnerability scanning on EC2 instances
- [ ] Penetration testing (production)
- [ ] Security audit logs reviewed
- [ ] Access key rotation verified

### Pre-Deployment Checks
```powershell
# Run before every deployment
terraform fmt -check -recursive
terraform validate
checkov -d terraform/
terraform plan | Out-File -FilePath plan.txt
# Review plan.txt for security issues
```

---

## 🚨 Security Incidents

### If Security Issue Detected:

1. **Immediate Actions**:
   - [ ] Isolate affected resources
   - [ ] Rotate all credentials
   - [ ] Review CloudTrail logs
   - [ ] Check GuardDuty findings

2. **Investigation**:
   - [ ] Determine scope of breach
   - [ ] Identify entry point
   - [ ] Review all API calls during incident window
   - [ ] Check for data exfiltration

3. **Remediation**:
   - [ ] Patch vulnerabilities
   - [ ] Update security groups
   - [ ] Rotate secrets
   - [ ] Apply least privilege principle

4. **Post-Incident**:
   - [ ] Document incident
   - [ ] Update security controls
   - [ ] Update runbooks
   - [ ] Train team on lessons learned

---

## 🎯 Compliance Frameworks

### CIS AWS Foundations Benchmark
- [ ] IAM password policy configured
- [ ] Root account MFA enabled
- [ ] CloudTrail enabled in all regions
- [ ] VPC Flow Logs enabled
- [ ] S3 bucket logging enabled
- [ ] Security groups don't allow unrestricted access
- [ ] EBS encryption enabled by default

### PCI DSS (if applicable)
- [ ] Network segmentation implemented
- [ ] Strong access controls
- [ ] Encryption in transit and at rest
- [ ] Logging and monitoring comprehensive
- [ ] Regular security testing

### HIPAA (if applicable)
- [ ] Data encryption required
- [ ] Audit logging enabled
- [ ] Access controls strict
- [ ] Backup and disaster recovery tested
- [ ] Business Associate Agreements in place

---

## 📈 Continuous Improvement

### Monthly Reviews
- [ ] Review IAM policies and roles
- [ ] Review security group rules
- [ ] Review CloudTrail unusual activities
- [ ] Review GuardDuty findings
- [ ] Review backup success rate
- [ ] Review costs for unusual spikes

### Quarterly Reviews
- [ ] Update AMIs to latest versions
- [ ] Review and update security documentation
- [ ] Test disaster recovery procedures
- [ ] Security training for team
- [ ] Third-party security audit (production)

---

## ✅ Sign-Off

| Security Area | Reviewed By | Date | Status |
|--------------|-------------|------|--------|
| Network Security | | | [ ] |
| Compute Security | | | [ ] |
| IAM | | | [ ] |
| Secrets Management | | | [ ] |
| Monitoring | | | [ ] |
| Backup/DR | | | [ ] |
| Compliance | | | [ ] |

**Final Security Approval**: _______________  
**Date**: _______________

---

## 🔍 Quick Security Audit Commands

```powershell
# Check for instances with public IPs (should only be bastion)
aws ec2 describe-instances --query 'Reservations[*].Instances[?PublicIpAddress!=`null`].[InstanceId,PublicIpAddress,Tags[?Key==`Name`].Value|[0]]' --output table

# Check for security groups allowing SSH from anywhere
aws ec2 describe-security-groups --query 'SecurityGroups[?IpPermissions[?FromPort==`22` && IpRanges[?CidrIp==`0.0.0.0/0`]]].[GroupName,GroupId]' --output table

# Check for unencrypted EBS volumes
aws ec2 describe-volumes --query 'Volumes[?Encrypted==`false`].[VolumeId,Size,State]' --output table

# Check for IAM users without MFA
aws iam list-users --query 'Users[*].UserName' --output text | ForEach-Object { aws iam list-mfa-devices --user-name $_ }

# Check CloudTrail status
aws cloudtrail describe-trails
aws cloudtrail get-trail-status --name <trail-name>

# Check GuardDuty findings
aws guardduty list-findings --detector-id <detector-id> --finding-criteria '{"Criterion":{"severity":{"Gte":[7]}}}'
```

---

**Security is a continuous process, not a one-time task.**

Review this checklist regularly and adapt it to your specific security requirements and compliance needs.
