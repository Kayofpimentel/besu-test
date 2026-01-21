# Besu and Simple Explorer Deployment

This project contains Helm charts and Terraform configurations to deploy Hyperledger Besu Ethereum client and a lightweight Simple Explorer web UI for browsing the Besu network on a Kubernetes cluster (Minikube).

## Architecture

- **Besu**: Ethereum client running in the `besu-network` namespace
- **Simple Explorer**: Lightweight web explorer that connects to Besu, running in the `explorer` namespace

## Prerequisites

- Kubernetes cluster (Minikube)
- Helm 3.x
- Terraform 1.x
- kubectl configured to access your cluster

## Deployment Options

### Option 1: Using Helm Directly

#### Deploy Besu

```bash
# Create besu namespace
kubectl create namespace besu-network

# Deploy Besu
helm install besu ./devops/besu-chart --namespace besu-network
```

#### Deploy Simple Explorer

```bash
# Create explorer namespace
kubectl create namespace explorer

# Deploy Simple Explorer
helm install simple-explorer ./devops/simple-explorer --namespace explorer
```

### Option 2: Using Terraform

```bash
cd devops/terraform

# Initialize Terraform
terraform init

# Plan the deployment
terraform plan

# Apply the deployment
terraform apply
```

## Configuration

### Besu Configuration

Edit `devops/besu-chart/values.yaml` to configure:
- Network (dev, mainnet, etc.)
- RPC/WebSocket endpoints
- Mining settings
- Resource limits

### Simple Explorer Configuration

Edit `devops/simple-explorer/values.yaml` to configure:
- Ethereum RPC URL (should point to Besu service)
- Network information (name / chainId)
- Resource limits

## Accessing the Services

### Besu
- RPC: `kubectl port-forward -n besu-network svc/besu 8545:8545`
- WebSocket: `kubectl port-forward -n besu-network svc/besu 8546:8546`

### Simple Explorer
- Web UI: `kubectl port-forward -n explorer svc/simple-explorer 80:80`
- Access at: http://localhost:80

## Troubleshooting

1. **Explorer can't connect to Besu**: Ensure the `rpcUrl` in `devops/simple-explorer/values.yaml` points to the correct Besu service URL (`http://besu.besu-network.svc.cluster.local:8545`)

2. **Database connection issues**: Check PostgreSQL pod logs and ensure the database is initialized

3. **Port forwarding issues**: Make sure the services are running and ports are correctly configured

## Recreating Infrastructure from Scratch

After destroying the infrastructure, you can recreate it using either method:

### Quick Recreation Script

Use the provided recreation scripts for a complete rebuild:

**Windows (PowerShell):**
```powershell
cd devops\terraform
.\recreate.ps1
```

**Linux/Mac:**
```bash
cd devops/terraform
./recreate.sh
```

### Manual Recreation

```bash
cd devops/terraform
terraform init
terraform apply
```