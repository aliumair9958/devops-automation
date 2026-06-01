#!/bin/bash

set -e

echo "============================================"
echo "  DevOps Automation - Terraform + Ansible"
echo "============================================"

# Step 1 - Terraform
echo ""
echo "[1/4] Initialising Terraform..."
cd terraform
terraform init

echo ""
echo "[2/4] Applying Terraform..."
terraform apply -auto-approve

# Step 2 - Grab the IP
echo ""
echo "[3/4] Grabbing server IP..."
SERVER_IP=$(terraform output -raw elastic_ip)
echo "Server IP: $SERVER_IP"

# Step 3 - Wait for server to be ready
echo ""
echo "Waiting 60 seconds for server to boot..."
sleep 60

# Step 4 - Run Ansible
echo ""
echo "[4/4] Running Ansible playbook..."
cd ../ansible

# Create inventory dynamically
cat > inventory.ini << EOF
[cicd_server]
$SERVER_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/cicd-key ansible_ssh_common_args='-o StrictHostKeyChecking=no'
EOF

ansible-playbook -i inventory.ini playbook.yml

echo ""
echo "============================================"
echo "  All done! Server is fully configured."
echo "  IP: $SERVER_IP"
echo "  Remember: terraform destroy when done!"
echo "============================================"