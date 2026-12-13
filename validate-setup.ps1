# Validation script to check if CI/CD setup is ready
# Usage: .\validate-setup.ps1

$ErrorActionPreference = "Continue"
$script:issues = @()
$script:warnings = @()
$script:successes = @()

function Test-Command {
    param([string]$Command)
    try {
        $null = Get-Command $Command -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

function Add-Issue {
    param([string]$Message)
    $script:issues += $Message
}

function Add-Warning {
    param([string]$Message)
    $script:warnings += $Message
}

function Add-Success {
    param([string]$Message)
    $script:successes += $Message
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "          CI/CD Setup Validation Script                         " -ForegroundColor Green
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Check 1: Required Tools
Write-Host "1️⃣  Checking required tools..." -ForegroundColor Yellow
Write-Host ""

@("terraform", "aws", "gh", "git") | ForEach-Object {
    $tool = $_
    Write-Host "   Checking $tool..." -NoNewline
    if (Test-Command $tool) {
        Write-Host " ✅" -ForegroundColor Green
        try {
            $version = & $tool --version 2>&1 | Select-Object -First 1
            Write-Host "      Version: $version" -ForegroundColor Gray
            Add-Success "$tool is installed"
        } catch {
            Write-Host "      (version check failed)" -ForegroundColor Yellow
        }
    } else {
        Write-Host " ❌" -ForegroundColor Red
        Add-Issue "$tool is not installed"
    }
}
Write-Host ""

# Check 2: AWS Configuration
Write-Host "2️⃣  Checking AWS configuration..." -ForegroundColor Yellow
Write-Host ""

try {
    $identity = aws sts get-caller-identity 2>&1 | ConvertFrom-Json
    Write-Host "   ✅ AWS CLI is configured" -ForegroundColor Green
    Write-Host "      Account: $($identity.Account)" -ForegroundColor Gray
    Write-Host "      User: $($identity.Arn)" -ForegroundColor Gray
    Add-Success "AWS CLI configured"
} catch {
    Write-Host "   ❌ AWS CLI is not configured" -ForegroundColor Red
    Write-Host "      Run: aws configure" -ForegroundColor Yellow
    Add-Issue "AWS CLI not configured"
}
Write-Host ""

# Check 3: GitHub Authentication
Write-Host "3️⃣  Checking GitHub authentication..." -ForegroundColor Yellow
Write-Host ""

try {
    $null = gh auth status 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ GitHub CLI is authenticated" -ForegroundColor Green
        $user = gh api user --jq '.login' 2>$null
        Write-Host "      User: $user" -ForegroundColor Gray
        Add-Success "GitHub CLI authenticated"
    } else {
        Write-Host "   ❌ GitHub CLI is not authenticated" -ForegroundColor Red
        Write-Host "      Run: gh auth login" -ForegroundColor Yellow
        Add-Issue "GitHub CLI not authenticated"
    }
} catch {
    Write-Host "   ❌ GitHub CLI authentication failed" -ForegroundColor Red
    Add-Issue "GitHub CLI authentication failed"
}
Write-Host ""

# Check 4: GitHub Secrets
Write-Host "4️⃣  Checking GitHub secrets..." -ForegroundColor Yellow
Write-Host ""

$requiredSecrets = @(
    "AWS_ROLE_ARN",
    "EC2_KEY_NAME",
    "SNS_EMAIL",
    "ALLOWED_SSH_CIDR",
    "SSH_PRIVATE_KEY"
)

try {
    $secrets = gh secret list 2>&1 | Out-String
    
    foreach ($secret in $requiredSecrets) {
        Write-Host "   Checking $secret..." -NoNewline
        if ($secrets -match $secret) {
            Write-Host " ✅" -ForegroundColor Green
            Add-Success "Secret $secret exists"
        } else {
            Write-Host " ❌" -ForegroundColor Red
            Add-Issue "Secret $secret is missing"
        }
    }
} catch {
    Write-Host "   ⚠️  Could not check secrets" -ForegroundColor Yellow
    Add-Warning "Could not verify GitHub secrets"
}
Write-Host ""

# Check 5: EC2 Key Pair
Write-Host "5️⃣  Checking EC2 key pair..." -ForegroundColor Yellow
Write-Host ""

$keyPath = "$HOME\.ssh\devsecops-key.pem"
Write-Host "   Looking for key at: $keyPath" -ForegroundColor Gray

if (Test-Path $keyPath) {
    Write-Host "   ✅ SSH key file exists" -ForegroundColor Green
    
    # Check permissions (Windows)
    try {
        $acl = Get-Acl $keyPath
        Write-Host "      Owner: $($acl.Owner)" -ForegroundColor Gray
        Add-Success "SSH key file found"
    } catch {
        Write-Host "      (could not check permissions)" -ForegroundColor Yellow
    }
} else {
    Write-Host "   ❌ SSH key file not found" -ForegroundColor Red
    Write-Host "      Create key: aws ec2 create-key-pair --key-name devsecops-key" -ForegroundColor Yellow
    Add-Issue "SSH key file not found at $keyPath"
}

# Check if key exists in AWS
try {
    $awsKey = aws ec2 describe-key-pairs --key-names devsecops-key 2>&1 | ConvertFrom-Json
    if ($awsKey.KeyPairs) {
        Write-Host "   ✅ Key pair exists in AWS" -ForegroundColor Green
        Add-Success "EC2 key pair exists in AWS"
    }
} catch {
    Write-Host "   ⚠️  Key pair not found in AWS" -ForegroundColor Yellow
    Add-Warning "EC2 key pair not found in AWS (may need to create)"
}
Write-Host ""

# Check 6: Terraform Files
Write-Host "6️⃣  Checking Terraform files..." -ForegroundColor Yellow
Write-Host ""

if (Test-Path "terraform") {
    Write-Host "   ✅ Terraform directory exists" -ForegroundColor Green
    
    $tfFiles = @("versions.tf", "provider.tf", "variables.tf", "terraform.tfvars", "main.tf", "outputs.tf")
    
    foreach ($file in $tfFiles) {
        $filePath = "terraform\$file"
        Write-Host "   Checking $file..." -NoNewline
        if (Test-Path $filePath) {
            Write-Host " ✅" -ForegroundColor Green
        } else {
            Write-Host " ❌" -ForegroundColor Red
            Add-Issue "Terraform file missing: $file"
        }
    }
    
    Add-Success "Terraform directory structure valid"
} else {
    Write-Host "   ❌ Terraform directory not found" -ForegroundColor Red
    Add-Issue "Terraform directory not found"
}
Write-Host ""

# Check 7: GitHub Workflows
Write-Host "7️⃣  Checking GitHub workflows..." -ForegroundColor Yellow
Write-Host ""

if (Test-Path ".github/workflows") {
    Write-Host "   ✅ Workflows directory exists" -ForegroundColor Green
    
    $workflows = @("checkov.yml", "docker-ci.yml", "terraform-ci.yml", "full-deployment.yml")
    
    foreach ($workflow in $workflows) {
        $workflowPath = ".github\workflows\$workflow"
        Write-Host "   Checking $workflow..." -NoNewline
        if (Test-Path $workflowPath) {
            $size = (Get-Item $workflowPath).Length
            if ($size -gt 0) {
                Write-Host " ✅ ($size bytes)" -ForegroundColor Green
            } else {
                Write-Host " ⚠️  (empty file)" -ForegroundColor Yellow
                Add-Warning "Workflow file is empty: $workflow"
            }
        } else {
            Write-Host " ❌" -ForegroundColor Red
            Add-Issue "Workflow file missing: $workflow"
        }
    }
    
    Add-Success "GitHub workflows configured"
} else {
    Write-Host "   ❌ Workflows directory not found" -ForegroundColor Red
    Add-Issue "GitHub workflows directory not found"
}
Write-Host ""

# Check 8: Ansible Files
Write-Host "8️⃣  Checking Ansible files..." -ForegroundColor Yellow
Write-Host ""

if (Test-Path "ansible") {
    Write-Host "   ✅ Ansible directory exists" -ForegroundColor Green
    
    $ansibleFiles = @(
        "ansible.cfg",
        "inventory\hosts.ini",
        "playbooks\prepare_servers.yml",
        "playbooks\deploy_application.yml"
    )
    
    foreach ($file in $ansibleFiles) {
        $filePath = "ansible\$file"
        Write-Host "   Checking $file..." -NoNewline
        if (Test-Path $filePath) {
            Write-Host " ✅" -ForegroundColor Green
        } else {
            Write-Host " ❌" -ForegroundColor Red
            Add-Issue "Ansible file missing: $file"
        }
    }
    
    Add-Success "Ansible directory structure valid"
} else {
    Write-Host "   ❌ Ansible directory not found" -ForegroundColor Red
    Add-Issue "Ansible directory not found"
}
Write-Host ""

# Summary
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "                        Summary                                  " -ForegroundColor Green
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

Write-Host "✅ Successes: $($script:successes.Count)" -ForegroundColor Green
if ($script:successes.Count -gt 0 -and $script:successes.Count -le 5) {
    $script:successes | ForEach-Object { Write-Host "   • $_" -ForegroundColor Gray }
}

Write-Host ""
Write-Host "⚠️  Warnings: $($script:warnings.Count)" -ForegroundColor Yellow
if ($script:warnings.Count -gt 0) {
    $script:warnings | ForEach-Object { Write-Host "   • $_" -ForegroundColor Gray }
}

Write-Host ""
Write-Host "❌ Issues: $($script:issues.Count)" -ForegroundColor Red
if ($script:issues.Count -gt 0) {
    $script:issues | ForEach-Object { Write-Host "   • $_" -ForegroundColor Gray }
}

Write-Host ""

# Overall status
if ($script:issues.Count -eq 0) {
    Write-Host "🎉 Setup validation PASSED!" -ForegroundColor Green
    Write-Host ""
    Write-Host "You are ready to deploy!" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "  1. Review terraform/terraform.tfvars" -ForegroundColor White
    Write-Host "  2. Deploy: gh workflow run terraform-ci.yml -f action=plan" -ForegroundColor White
    Write-Host "  3. Apply: gh workflow run terraform-ci.yml -f action=apply" -ForegroundColor White
    exit 0
} else {
    Write-Host "⚠️  Setup validation FAILED" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please fix the issues above before deploying." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "For help, see:" -ForegroundColor Yellow
    Write-Host "  • DEPLOYMENT_GUIDE.md" -ForegroundColor White
    Write-Host "  • CI_CD_SETUP.md" -ForegroundColor White
    exit 1
}
