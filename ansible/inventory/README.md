# Ansible Inventory

This directory contains the Ansible inventory files that define the target hosts for deployment.

## Files

- `hosts.ini` - Static inventory file with EC2 instance IPs
- `dynamic_inventory.py` - Dynamic inventory script (optional)

## Usage

### Manual Update

After deploying infrastructure with Terraform, update `hosts.ini` with the actual private IPs:

```bash
# Get IPs from Terraform
cd ../terraform
terraform output app_private_ips

# Update ansible/inventory/hosts.ini with these IPs
```

### Automatic Update (CI/CD)

The CI/CD pipeline automatically updates the inventory from Terraform outputs.

## Inventory Structure

```ini
[app_servers]
app-1 ansible_host=10.0.11.x
app-2 ansible_host=10.0.12.x

[app_servers:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/devsecops-key.pem
ansible_ssh_common_args='-o ProxyJump=bastion'
ansible_python_interpreter=/usr/bin/python3
```

## SSH Configuration

Before running Ansible, configure SSH for bastion jump:

```bash
# ~/.ssh/config
Host bastion
  HostName <bastion-public-ip>
  User ubuntu
  IdentityFile ~/.ssh/devsecops-key.pem

Host app-*
  User ubuntu
  IdentityFile ~/.ssh/devsecops-key.pem
  ProxyJump bastion
```

## Testing Connectivity

```bash
# Test ping
ansible all -i hosts.ini -m ping

# Test with bastion jump
ansible all -i hosts.ini -m ping -v
```

## Variables

Group variables can be defined in `group_vars/app_servers.yml` for more complex configurations.
