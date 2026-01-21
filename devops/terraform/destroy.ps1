Write-Host "Destroying Besu and Explorer infrastructure..."

Set-Location $PSScriptRoot

Write-Host "Running terraform destroy..."
terraform destroy -auto-approve

Write-Host ""
Write-Host "Cleaning up any remaining resources..."

Write-Host "Deleting namespaces (this will remove all resources in them)..."
kubectl delete namespace besu-network --ignore-not-found=true
kubectl delete namespace explorer --ignore-not-found=true

Write-Host ""
Write-Host "Waiting for namespaces to be fully deleted..."
Start-Sleep -Seconds 10

Write-Host "Checking for any remaining PVCs..."
$pvcText = kubectl get pvc --all-namespaces 2>$null | Out-String
if ($pvcText -match "besu" -or $pvcText -match "explorer") {
    Write-Host "Found remaining PVCs, deleting them..."
    kubectl delete pvc --all-namespaces -l app.kubernetes.io/name=besu --ignore-not-found=true
    kubectl delete pvc --all-namespaces -l app.kubernetes.io/name=simple-explorer --ignore-not-found=true
} else {
    Write-Host "No remaining PVCs found."
}

Write-Host ""
Write-Host "Checking for any remaining services..."
$svcText = kubectl get svc --all-namespaces 2>$null | Out-String
if ($svcText -match "besu" -or $svcText -match "explorer") {
    Write-Host "Found remaining services, they should be cleaned up by namespace deletion."
} else {
    Write-Host "No remaining services found."
}

Write-Host ""
Write-Host "Infrastructure destruction complete!"
Write-Host "You can now recreate the infrastructure from scratch."
Write-Host ""
