# Kubernetes Deployment Guide for HomeTutorFinder

This directory contains Kubernetes manifests for deploying the HomeTutorFinder application.

## Prerequisites

1. Kubernetes cluster (local with minikube/k3d or cloud-based)
2. kubectl configured to access your cluster
3. Docker images built and available:
   - `hometutor-backend:latest`
   - `hometutor-frontend:latest`

## Building Docker Images

Before deploying to Kubernetes, you need to build and push your Docker images:

### Option 1: Using Docker Desktop / Local Registry

```bash
# Build backend image
cd backend
docker build -f backend.Dockerfile -t hometutor-backend:latest .

# Build frontend image
cd ../frontend
docker build -f frontend.Dockerfile -t hometutor-frontend:latest .
```

### Option 2: Using Minikube's Docker daemon

```bash
# Start minikube
minikube start

# Use minikube's Docker daemon
eval $(minikube docker-env)

# Build images
cd backend
docker build -f backend.Dockerfile -t hometutor-backend:latest .

cd ../frontend
docker build -f frontend.Dockerfile -t hometutor-frontend:latest .
```

## Deployment Steps

### 1. Create Namespace

```bash
kubectl apply -f namespace.yaml
```

### 2. Create MySQL Secret

```bash
kubectl apply -f mysql-secret.yaml
```

### 3. Create MySQL Persistent Volume Claim

```bash
kubectl apply -f mysql-pvc.yaml
```

### 4. Deploy MySQL

```bash
kubectl apply -f mysql-deployment.yaml
```

Wait for MySQL to be ready:
```bash
kubectl wait --for=condition=ready pod -l app=mysql -n hometutor --timeout=300s
```

### 5. Create Backend ConfigMap

```bash
kubectl apply -f backend-configmap.yaml
```

### 6. Deploy Backend

```bash
kubectl apply -f backend-deployment.yaml
```

### 7. Deploy Frontend

```bash
kubectl apply -f frontend-deployment.yaml
```

### 8. (Optional) Deploy Ingress

If you have an ingress controller installed (e.g., NGINX Ingress):

```bash
kubectl apply -f ingress.yaml
```

## Quick Deploy (All at Once)

```bash
kubectl apply -f namespace.yaml
kubectl apply -f mysql-secret.yaml
kubectl apply -f mysql-pvc.yaml
kubectl apply -f mysql-deployment.yaml
kubectl apply -f backend-configmap.yaml
kubectl apply -f backend-deployment.yaml
kubectl apply -f frontend-deployment.yaml
kubectl apply -f ingress.yaml
```

## Accessing the Application

### Using Port Forwarding

**Frontend:**
```bash
kubectl port-forward -n hometutor service/frontend 5173:80
```
Access at: http://localhost:5173

**Backend:**
```bash
kubectl port-forward -n hometutor service/backend 1202:1202
```
Access at: http://localhost:1202

### Using LoadBalancer (if supported)

The frontend service is configured as LoadBalancer. Get the external IP:

```bash
kubectl get svc -n hometutor frontend
```

### Using Ingress

If ingress is deployed, add to your `/etc/hosts` (or `C:\Windows\System32\drivers\etc\hosts` on Windows):

```
<INGRESS_IP> hometutor.local
```

Then access:
- Frontend: http://hometutor.local
- Backend API: http://hometutor.local/api

## Checking Deployment Status

```bash
# Check all pods
kubectl get pods -n hometutor

# Check services
kubectl get svc -n hometutor

# Check deployments
kubectl get deployments -n hometutor

# View logs
kubectl logs -n hometutor -l app=backend
kubectl logs -n hometutor -l app=frontend
kubectl logs -n hometutor -l app=mysql
```

## Troubleshooting

### Pods not starting

```bash
# Describe pod to see events
kubectl describe pod <pod-name> -n hometutor

# Check logs
kubectl logs <pod-name> -n hometutor
```

### MySQL connection issues

```bash
# Check if MySQL is ready
kubectl get pods -n hometutor -l app=mysql

# Test MySQL connection from backend pod
kubectl exec -it -n hometutor <backend-pod-name> -- sh
# Then try: nc -zv mysql 3306
```

### Image pull errors

Make sure your Docker images are available:
- If using minikube: Use `eval $(minikube docker-env)` before building
- If using a registry: Update image names in deployment files to include registry URL

## Cleanup

To remove all resources:

```bash
kubectl delete namespace hometutor
```

Or delete individual resources:

```bash
kubectl delete -f ingress.yaml
kubectl delete -f frontend-deployment.yaml
kubectl delete -f backend-deployment.yaml
kubectl delete -f backend-configmap.yaml
kubectl delete -f mysql-deployment.yaml
kubectl delete -f mysql-pvc.yaml
kubectl delete -f mysql-secret.yaml
kubectl delete -f namespace.yaml
```

