#!/usr/bin/env bash
# Writes the Ansible inventory from the Terraform output
set -euo pipefail
cd "$(dirname "$0")/.."
IP=$(terraform -chdir=terraform output -raw public_ip)
cat > ansible/inventory.ini <<INV
[gitea]
$IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/project3
INV
