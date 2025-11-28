# Kubernetes Deployment Script for HomeTutorFinder (PowerShell)
# This script deploys all Kubernetes resources in the correct order

$ErrorActionPreference = "Stop"

Write-Host "🚀 Starting Kubernetes deployment for HomeTutorFinder..." -ForegroundColor Cyan

# Check if kubectl is available
try {
    $null = Get-Command kubectl -ErrorAction Stop
    Write-Host "✓ kubectl found" -ForegroundColor Green
} catch {
    Write-Host "✗ kubectl is not installed. Please install kubectl first." -ForegroundColor Red
    exit 1
}

# Check if cluster is accessible
try {
    $null = kubectl cluster-info 2>&1
    Write-Host "✓ Connected to Kubernetes cluster" -ForegroundColor Green
} catch {
    Write-Host "✗ Cannot connect to Kubernetes cluster. Please check your kubeconfig." -ForegroundColor Red
    exit 1
}

# Deploy resources in order
Write-Host ""
Write-Host "📦 Creating namespace..." -ForegroundColor Yellow
kubectl apply -f namespace.yaml
Write-Host "✓ Namespace created" -ForegroundColor Green

Write-Host ""
Write-Host "🔐 Creating MySQL secret..." -ForegroundColor Yellow
kubectl apply -f mysql-secret.yaml
Write-Host "✓ MySQL secret created" -ForegroundColor Green

Write-Host ""
Write-Host "💾 Creating MySQL PVC..." -ForegroundColor Yellow
kubectl apply -f mysql-pvc.yaml
Write-Host "✓ MySQL PVC created" -ForegroundColor Green

Write-Host ""
Write-Host "🗄️  Deploying MySQL..." -ForegroundColor Yellow
kubectl apply -f mysql-deployment.yaml
Write-Host "✓ MySQL deployment created" -ForegroundColor Green

Write-Host ""
Write-Host "⏳ Waiting for MySQL to be ready..." -ForegroundColor Yellow
try {
    kubectl wait --for=condition=ready pod -l app=mysql -n hometutor --timeout=300s
    Write-Host "✓ MySQL is ready" -ForegroundColor Green
} catch {
    Write-Host "⚠ MySQL pod not ready yet. Continuing anyway..." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "⚙️  Creating backend ConfigMap..." -ForegroundColor Yellow
kubectl apply -f backend-configmap.yaml
Write-Host "✓ Backend ConfigMap created" -ForegroundColor Green

Write-Host ""
Write-Host "🔧 Deploying backend..." -ForegroundColor Yellow
kubectl apply -f backend-deployment.yaml
Write-Host "✓ Backend deployment created" -ForegroundColor Green

Write-Host ""
Write-Host "🎨 Deploying frontend..." -ForegroundColor Yellow
kubectl apply -f frontend-deployment.yaml
Write-Host "✓ Frontend deployment created" -ForegroundColor Green

Write-Host ""
Write-Host "🌐 Deploying ingress (optional)..." -ForegroundColor Yellow
try {
    kubectl apply -f ingress.yaml 2>&1 | Out-Null
    Write-Host "✓ Ingress created" -ForegroundColor Green
} catch {
    Write-Host "⚠ Ingress creation failed (may not have ingress controller installed)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "✅ Deployment complete!" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Checking deployment status..." -ForegroundColor Cyan
kubectl get pods -n hometutor
Write-Host ""
kubectl get svc -n hometutor

Write-Host ""
Write-Host "🔍 To check logs:" -ForegroundColor Cyan
Write-Host "   kubectl logs -n hometutor -l app=backend"
Write-Host "   kubectl logs -n hometutor -l app=frontend"
Write-Host "   kubectl logs -n hometutor -l app=mysql"
Write-Host ""
Write-Host "🌐 To access the application:" -ForegroundColor Cyan
Write-Host "   Frontend: kubectl port-forward -n hometutor service/frontend 5173:80"
Write-Host "   Backend:  kubectl port-forward -n hometutor service/backend 1202:1202"

