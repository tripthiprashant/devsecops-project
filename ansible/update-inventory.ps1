# PowerShell script to update Ansible inventory from Terraform outputs
# Usage: .\update-inventory.ps1

Write-Host "🔄 Updating Ansible inventory from Terraform outputs..." -ForegroundColor Cyan
Write-Host ""

# Check if terraform directory exists
if (-not (Test-Path "../terraform")) {
    Write-Host "❌ Error: Terraform directory not found" -ForegroundColor Red
    Write-Host "Please run this script from the ansible directory"
    exit 1
}

Set-Location "../terraform"

# Check if Terraform is initialized
if (-not (Test-Path ".terraform")) {
    Write-Host "❌ Error: Terraform not initialized" -ForegroundColor Red
    Write-Host "Run 'terraform init' first"
    exit 1
}

# Get outputs
Write-Host "📊 Getting Terraform outputs..." -ForegroundColor Yellow

try {
    $BASTION_IP = terraform output -raw bastion_public_ip 2>$null
    $APP_IPS_JSON = terraform output -json app_private_ips 2>$null
    $APP_IPS = $APP_IPS_JSON | ConvertFrom-Json
} catch {
    Write-Host "❌ Error: Could not get outputs from Terraform" -ForegroundColor Red
    Write-Host "Make sure infrastructure is deployed"
    exit 1
}

if (-not $BASTION_IP) {
    Write-Host "❌ Error: Could not get bastion IP from Terraform" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Bastion IP: $BASTION_IP" -ForegroundColor Green
Write-Host "✅ App IPs: $($APP_IPS -join ', ')" -ForegroundColor Green
Write-Host ""

$APP_1_IP = $APP_IPS[0]
$APP_2_IP = $APP_IPS[1]

# Update inventory file
Set-Location "../ansible"

Write-Host "📝 Updating inventory/hosts.ini..." -ForegroundColor Yellow

$inventoryContent = @"
[app_servers]
app-1 ansible_host=$APP_1_IP
app-2 ansible_host=$APP_2_IP

[app_servers:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=$HOME/.ssh/devsecops-key.pem
ansible_ssh_common_args='-o ProxyJump=bastion'
ansible_python_interpreter=/usr/bin/python3

[bastion]
bastion ansible_host=$BASTION_IP

[bastion:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=$HOME/.ssh/devsecops-key.pem
ansible_python_interpreter=/usr/bin/python3
"@

$inventoryContent | Out-File -FilePath "inventory/hosts.ini" -Encoding UTF8

Write-Host "✅ Inventory updated successfully!" -ForegroundColor Green
Write-Host ""
Get-Content "inventory/hosts.ini"
Write-Host ""

# Update SSH config
Write-Host "📝 Updating SSH config..." -ForegroundColor Yellow

$sshDir = "$HOME\.ssh"
if (-not (Test-Path $sshDir)) {
    New-Item -ItemType Directory -Path $sshDir -Force | Out-Null
}

$sshConfigPath = "$sshDir\config"

# Backup existing config
if (Test-Path $sshConfigPath) {
    Copy-Item $sshConfigPath "$sshConfigPath.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
}

$sshConfig = @"

# DevSecOps Bastion Host
Host bastion
  HostName $BASTION_IP
  User ubuntu
  IdentityFile ~/.ssh/devsecops-key.pem
  StrictHostKeyChecking no
  UserKnownHostsFile=/dev/null

Host app-*
  User ubuntu
  IdentityFile ~/.ssh/devsecops-key.pem
  ProxyJump bastion
  StrictHostKeyChecking no
  UserKnownHostsFile=/dev/null
"@

# Check if bastion config exists
if (Test-Path $sshConfigPath) {
    $existingConfig = Get-Content $sshConfigPath -Raw
    if ($existingConfig -notmatch "Host bastion") {
        Add-Content -Path $sshConfigPath -Value $sshConfig
        Write-Host "✅ SSH config updated" -ForegroundColor Green
    } else {
        Write-Host "✅ SSH config already exists (not modified)" -ForegroundColor Green
    }
} else {
    $sshConfig | Out-File -FilePath $sshConfigPath -Encoding UTF8
    Write-Host "✅ SSH config created" -ForegroundColor Green
}

Write-Host ""
Write-Host "🧪 Testing connectivity..." -ForegroundColor Yellow

# Test ping
$pingTest = ansible all -i inventory/hosts.ini -m ping 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Ansible connectivity test passed!" -ForegroundColor Green
} else {
    Write-Host "⚠️  Warning: Ansible connectivity test failed" -ForegroundColor Yellow
    Write-Host "This might be normal if servers are still initializing"
}

Write-Host ""
Write-Host "✅ All done!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Test connectivity: ansible all -i inventory/hosts.ini -m ping"
Write-Host "  2. Prepare servers: ansible-playbook -i inventory/hosts.ini playbooks/prepare_servers.yml"
Write-Host "  3. Deploy app: ansible-playbook -i inventory/hosts.ini playbooks/deploy_application.yml"
