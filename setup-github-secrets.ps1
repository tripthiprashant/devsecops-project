# PowerShell script to set up GitHub secrets for CI/CD pipeline
# Usage: .\setup-github-secrets.ps1

Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "           GitHub Secrets Setup for CI/CD Pipeline              " -ForegroundColor Green
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Check if gh CLI is installed
try {
    $null = gh --version
    Write-Host "✅ GitHub CLI is installed" -ForegroundColor Green
} catch {
    Write-Host "❌ GitHub CLI (gh) is not installed" -ForegroundColor Red
    Write-Host "Install from: https://cli.github.com/" -ForegroundColor Yellow
    exit 1
}

# Check if logged in
try {
    $null = gh auth status 2>&1
    Write-Host "✅ Logged in to GitHub CLI" -ForegroundColor Green
} catch {
    Write-Host "❌ Not logged in to GitHub CLI" -ForegroundColor Red
    Write-Host "Run: gh auth login" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Function to set secret
function Set-GitHubSecret {
    param(
        [string]$SecretName,
        [string]$Description,
        [bool]$IsFile = $false
    )
    
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
    Write-Host "Setting: $SecretName" -ForegroundColor Cyan
    Write-Host "Description: $Description" -ForegroundColor White
    Write-Host ""
    
    if ($IsFile) {
        $filePath = Read-Host "Enter file path (or leave empty to skip)"
        if ([string]::IsNullOrWhiteSpace($filePath)) {
            Write-Host "⏭️  Skipped" -ForegroundColor Yellow
            Write-Host ""
            return
        }
        
        $filePath = $filePath.Trim('"').Trim("'")
        
        if (-not (Test-Path $filePath)) {
            Write-Host "⚠️  File not found: $filePath" -ForegroundColor Yellow
            $skip = Read-Host "Skip this secret? (y/n)"
            if ($skip -eq "y") {
                Write-Host "⏭️  Skipped" -ForegroundColor Yellow
                Write-Host ""
                return
            }
        } else {
            Get-Content $filePath -Raw | gh secret set $SecretName
            Write-Host "✅ Secret set from file" -ForegroundColor Green
        }
    } else {
        $secretValue = Read-Host "Enter value (or leave empty to skip)" -MaskInput
        if ([string]::IsNullOrWhiteSpace($secretValue)) {
            Write-Host "⏭️  Skipped" -ForegroundColor Yellow
            Write-Host ""
            return
        }
        
        $secretValue | gh secret set $SecretName
        Write-Host "✅ Secret set" -ForegroundColor Green
    }
    Write-Host ""
}

# AWS ROLE ARN
Write-Host "1️⃣  AWS IAM Role for OIDC Authentication" -ForegroundColor Yellow
Write-Host ""
Write-Host "This is the IAM role that GitHub Actions will assume." -ForegroundColor White
Write-Host "Format: arn:aws:iam::ACCOUNT_ID:role/ROLE_NAME" -ForegroundColor Gray
Write-Host ""
Write-Host "If you don't have this yet, you can:" -ForegroundColor White
Write-Host "  1. Deploy OIDC module: cd terraform && terraform apply -target=module.oidc" -ForegroundColor Gray
Write-Host "  2. Or manually create in AWS IAM Console" -ForegroundColor Gray
Write-Host ""
Set-GitHubSecret -SecretName "AWS_ROLE_ARN" -Description "IAM role ARN for OIDC" -IsFile $false

# EC2 KEY NAME
Write-Host "2️⃣  EC2 Key Pair Name" -ForegroundColor Yellow
Write-Host ""
Write-Host "Name of your EC2 key pair in AWS (not the file name)." -ForegroundColor White
Write-Host "Example: devsecops-key" -ForegroundColor Gray
Write-Host ""
Set-GitHubSecret -SecretName "EC2_KEY_NAME" -Description "EC2 key pair name" -IsFile $false

# SNS EMAIL
Write-Host "3️⃣  SNS Email Address" -ForegroundColor Yellow
Write-Host ""
Write-Host "Email address for CloudWatch alarm notifications." -ForegroundColor White
Write-Host "Example: your-email@example.com" -ForegroundColor Gray
Write-Host ""
Set-GitHubSecret -SecretName "SNS_EMAIL" -Description "Email for SNS notifications" -IsFile $false

# ALLOWED SSH CIDR
Write-Host "4️⃣  Allowed SSH CIDR" -ForegroundColor Yellow
Write-Host ""
Write-Host "Your IP address in CIDR notation for SSH access." -ForegroundColor White
Write-Host "Get your IP: curl https://api.ipify.org" -ForegroundColor Gray
Write-Host "Example: 1.2.3.4/32" -ForegroundColor Gray
Write-Host ""
try {
    $currentIP = (Invoke-WebRequest -Uri "https://api.ipify.org" -UseBasicParsing).Content
    Write-Host "Your current IP: $currentIP" -ForegroundColor Cyan
    Write-Host "Suggested value: $currentIP/32" -ForegroundColor Green
} catch {
    Write-Host "Could not detect current IP" -ForegroundColor Yellow
}
Write-Host ""
Set-GitHubSecret -SecretName "ALLOWED_SSH_CIDR" -Description "IP address for SSH access" -IsFile $false

# SSH PRIVATE KEY
Write-Host "5️⃣  SSH Private Key" -ForegroundColor Yellow
Write-Host ""
Write-Host "Full content of your SSH private key file." -ForegroundColor White
Write-Host "Path to key file (e.g., $HOME\.ssh\devsecops-key.pem)" -ForegroundColor Gray
Write-Host ""
Set-GitHubSecret -SecretName "SSH_PRIVATE_KEY" -Description "SSH private key content" -IsFile $true

# Summary
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "                     Setup Complete!                             " -ForegroundColor Green
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

Write-Host "📋 Verifying secrets..." -ForegroundColor Yellow
Write-Host ""

gh secret list

Write-Host ""
Write-Host "✅ All secrets are configured!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Test workflows: gh workflow run checkov.yml" -ForegroundColor White
Write-Host "  2. Deploy infrastructure: gh workflow run terraform-ci.yml -f action=plan" -ForegroundColor White
Write-Host "  3. Full deployment: gh workflow run full-deployment.yml -f terraform_action=apply" -ForegroundColor White
Write-Host ""
