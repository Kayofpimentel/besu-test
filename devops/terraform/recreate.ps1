Write-Host "Recreating Besu and Explorer infrastructure from scratch..."

Set-Location $PSScriptRoot

Write-Host "Initializing Terraform..."
terraform init

Write-Host "Applying infrastructure..."
terraform apply -auto-approve

Write-Host ""
Write-Host "Infrastructure recreation complete!"
Write-Host "Check the status with: kubectl get all --all-namespaces"