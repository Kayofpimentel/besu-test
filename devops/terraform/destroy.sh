#!/bin/bash

echo "Destroying Besu and Explorer infrastructure..."

# Change to the script directory
cd "$(dirname "$0")"

echo "Running terraform destroy..."
terraform destroy -auto-approve

echo ""
echo "Cleaning up any remaining resources..."

echo "Deleting namespaces (this will remove all resources in them)..."
kubectl delete namespace besu-network --ignore-not-found=true
kubectl delete namespace explorer --ignore-not-found=true

echo ""
echo "Waiting for namespaces to be fully deleted..."
sleep 10

echo "Checking for any remaining PVCs..."
if kubectl get pvc --all-namespaces | grep -q "besu\|explorer"; then
    echo "Found remaining PVCs, deleting them..."
    kubectl delete pvc --all-namespaces -l app.kubernetes.io/name=besu --ignore-not-found=true
    kubectl delete pvc --all-namespaces -l app.kubernetes.io/name=simple-explorer --ignore-not-found=true
else
    echo "No remaining PVCs found."
fi

echo ""
echo "Checking for any remaining services..."
if kubectl get svc --all-namespaces | grep -q "besu\|explorer"; then
    echo "Found remaining services, they should be cleaned up by namespace deletion."
else
    echo "No remaining services found."
fi

echo ""
echo "Infrastructure destruction complete!"
echo "You can now recreate the infrastructure from scratch."
echo ""