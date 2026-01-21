# Besu Network Deployment Instructions for Minikube

## Prerequisites
- **Minikube**: Ensure Minikube is started and running.
  ```
  minikube start
  ```
- **Helm**: Ensure Helm is installed (version 3.x recommended).
- **kubectl**: Configured to point to your Minikube cluster.

## Step-by-Step Deployment

1. **Navigate to the Project Root**:
   Change to the workspace directory where the chart is located.
   ```
   cd D:\Workspace\besu-teste
   ```

2. **Create the Namespace (if not already created)**:
   The namespace `besu-network` should already exist from previous attempts, but you can ensure it's created.
   ```
   kubectl create namespace besu-network --dry-run=client -o yaml | kubectl apply -f -
   ```

3. **Install the Helm Chart**:
   Use the correct path to the chart (`./devops/besu-chart`). This deploys the Besu node(s) with the configuration from `values.yaml`.
   ```
   helm install besu ./devops/besu-chart -n besu-network
   ```
   - **Expected Output**: Something like:
     ```
     NAME: besu
     LAST DEPLOYED: [timestamp]
     NAMESPACE: besu-network
     STATUS: deployed
     REVISION: 1
     ```

4. **Verify Deployment**:
   Check that the resources are created and the pod is running.
   ```
   kubectl get all -n besu-network
   ```
   - You should see:
     - A Deployment (`besu`)
     - A Service (`besu`) exposing ports 8545 (RPC), 8546 (WS), 30303 (P2P)
     - A Pod (e.g., `besu-<hash>`) in `Running` status
     - A PVC (`besu-pvc`) bound to storage

5. **Check Pod Logs (if needed)**:
   If the pod isn't starting, inspect the logs for errors.
   ```
   kubectl logs -f deployment/besu -n besu-network
   ```

6. **Access the Besu Node**:
   - **Port Forwarding**: To access the RPC API from your local machine, forward the port.
     ```
     kubectl port-forward svc/besu 8545:8545 -n besu-network
     ```
     - This runs in the background. You can now connect to `http://localhost:8545` for RPC calls.
   - **Direct Access Inside Cluster**: Use `kubectl exec` to interact with the pod if needed.
     ```
     kubectl exec -it deployment/besu -n besu-network -- /bin/bash
     ```

## Configuration Notes
- **values.yaml**: Customize settings like `replicaCount` (default: 1), network (`dev`), mining (`enabled: true`), and ports. For a multi-node network, increase `replicaCount` and adjust configurations for peer discovery.
- **Persistence**: Enabled by default, using a 10Gi PVC for Besu data. If you need to reset, delete the PVC and redeploy.
- **Scaling**: To add more nodes, update `replicaCount` in `values.yaml` and run:
  ```
  helm upgrade besu ./devops/besu-chart -n besu-network
  ```

## Troubleshooting
- **Pod Stuck in Pending**: Check PVC binding with `kubectl get pvc -n besu-network`. Ensure Minikube has sufficient resources.
- **Image Pull Issues**: If the image fails to pull, check network connectivity or use `minikube image load hyperledger/besu:24.1.0`.
- **Uninstall**: To remove the deployment:
  ```
  helm uninstall besu -n besu-network
  kubectl delete namespace besu-network  # Optional, removes all resources
  ```

## Commands Run During Setup
- `minikube status` - Checked Minikube status.
- `kubectl get namespaces` - Verified namespace existence.
- `helm install besu ./devops/besu-chart -n besu-network` - Installed the chart (corrected path).
- `kubectl get pods -n besu-network` - Checked pod status.
- `kubectl get deployments -n besu-network` - Checked deployment status.
- `helm status besu -n besu-network` - Verified Helm release status.
- `kubectl get all -n besu-network` - Listed all resources.
- `kubectl describe pod besu-5b47f7bfdf-bclxq -n besu-network` - Described pod for details.
- `kubectl get pvc -n besu-network` - Checked PVC status.
- `kubectl get pods -n besu-network -w` - Watched pods until running.
- `kubectl port-forward svc/besu 8545:8545 -n besu-network` - Set up port forwarding.

The Besu network is now running in Minikube. You can interact with it via the RPC endpoint at `localhost:8545` (after port forwarding).