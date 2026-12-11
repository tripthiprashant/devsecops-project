#!/bin/bash
# Update Ansible inventory from Terraform outputs
# Usage: ./update-inventory.sh

set -e

echo "🔄 Updating Ansible inventory from Terraform outputs..."
echo ""

# Check if terraform directory exists
if [ ! -d "../terraform" ]; then
    echo "❌ Error: Terraform directory not found"
    echo "Please run this script from the ansible directory"
    exit 1
fi

cd ../terraform

# Check if Terraform is initialized
if [ ! -d ".terraform" ]; then
    echo "❌ Error: Terraform not initialized"
    echo "Run 'terraform init' first"
    exit 1
fi

# Get outputs
echo "📊 Getting Terraform outputs..."
BASTION_IP=$(terraform output -raw bastion_public_ip 2>/dev/null || echo "")
APP_IPS=$(terraform output -json app_private_ips 2>/dev/null || echo "[]")

if [ -z "$BASTION_IP" ] || [ "$BASTION_IP" == "" ]; then
    echo "❌ Error: Could not get bastion IP from Terraform"
    echo "Make sure infrastructure is deployed"
    exit 1
fi

echo "✅ Bastion IP: $BASTION_IP"
echo "✅ App IPs: $APP_IPS"
echo ""

# Parse app IPs
APP_1_IP=$(echo $APP_IPS | jq -r '.[0]' || echo "")
APP_2_IP=$(echo $APP_IPS | jq -r '.[1]' || echo "")

if [ -z "$APP_1_IP" ] || [ "$APP_1_IP" == "null" ]; then
    echo "❌ Error: Could not parse app server IPs"
    exit 1
fi

# Update inventory file
cd ../ansible

echo "📝 Updating inventory/hosts.ini..."

cat > inventory/hosts.ini <<EOF
[app_servers]
app-1 ansible_host=$APP_1_IP
app-2 ansible_host=$APP_2_IP

[app_servers:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/devsecops-key.pem
ansible_ssh_common_args='-o ProxyJump=bastion'
ansible_python_interpreter=/usr/bin/python3

[bastion]
bastion ansible_host=$BASTION_IP

[bastion:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/devsecops-key.pem
ansible_python_interpreter=/usr/bin/python3
EOF

echo "✅ Inventory updated successfully!"
echo ""
cat inventory/hosts.ini
echo ""

# Update SSH config
echo "📝 Updating SSH config..."

mkdir -p ~/.ssh

# Backup existing config
if [ -f ~/.ssh/config ]; then
    cp ~/.ssh/config ~/.ssh/config.backup.$(date +%s)
fi

# Check if bastion config exists
if ! grep -q "Host bastion" ~/.ssh/config 2>/dev/null; then
    cat >> ~/.ssh/config <<EOF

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
EOF
    echo "✅ SSH config updated"
else
    # Update existing bastion IP
    sed -i.bak "s/Host bastion -H.*/Host bastion -H $BASTION_IP/" ~/.ssh/config 2>/dev/null || true
    echo "✅ SSH config already exists (not modified)"
fi

echo ""
echo "🧪 Testing connectivity..."

# Test ping
if ansible all -i inventory/hosts.ini -m ping > /dev/null 2>&1; then
    echo "✅ Ansible connectivity test passed!"
else
    echo "⚠️  Warning: Ansible connectivity test failed"
    echo "This might be normal if servers are still initializing"
fi

echo ""
echo "✅ All done!"
echo ""
echo "Next steps:"
echo "  1. Test connectivity: ansible all -i inventory/hosts.ini -m ping"
echo "  2. Prepare servers: ansible-playbook -i inventory/hosts.ini playbooks/prepare_servers.yml"
echo "  3. Deploy app: ansible-playbook -i inventory/hosts.ini playbooks/deploy_application.yml"
