#!/bin/bash
# Application Server User Data Script
# This script runs on first boot to configure the application server

set -e

# Update system packages
apt-get update
apt-get upgrade -y

# Set hostname
hostnamectl set-hostname ${hostname}

# Install essential packages
apt-get install -y \
    curl \
    wget \
    vim \
    htop \
    net-tools \
    unzip \
    jq \
    nginx

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install
rm -rf aws awscliv2.zip

# Install AWS Systems Manager agent
snap start amazon-ssm-agent

# Configure Nginx as simple web server
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>DevSecOps Demo</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
        }
        .container {
            text-align: center;
            background: rgba(255,255,255,0.1);
            padding: 50px;
            border-radius: 20px;
            backdrop-filter: blur(10px);
        }
        h1 { font-size: 3em; margin: 0; }
        p { font-size: 1.5em; }
        .hostname { 
            background: rgba(255,255,255,0.2);
            padding: 15px;
            border-radius: 10px;
            margin-top: 20px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 DevSecOps Infrastructure</h1>
        <p>AWS Infrastructure with Terraform</p>
        <div class="hostname">
            <strong>Server:</strong> ${hostname}
        </div>
        <div class="hostname">
            <strong>Status:</strong> ✅ Running
        </div>
    </div>
</body>
</html>
EOF

# Configure Nginx to listen on the specified port
cat > /etc/nginx/sites-available/default <<EOF
server {
    listen ${app_port} default_server;
    listen [::]:${app_port} default_server;

    root /var/www/html;
    index index.html;

    server_name _;

    location / {
        try_files \$uri \$uri/ =404;
    }

    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }
}
EOF

# Start and enable Nginx
systemctl restart nginx
systemctl enable nginx

# Log completion
echo "Application server setup completed at $(date)" >> /var/log/user-data.log
