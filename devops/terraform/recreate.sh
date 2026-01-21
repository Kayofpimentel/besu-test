#!/bin/bash

echo "Recreating Besu and Explorer infrastructure from scratch..."

cd "$(dirname "$0")"

echo "Initializing Terraform..."
terraform init

echo "Applying infrastructure..."
terraform apply -auto-approve

echo ""
echo "Infrastructure recreation complete!"
echo "Check the status with: kubectl get all --all-namespaces"