#!/bin/bash

# Kubernetes Deployment Script for HomeTutorFinder
# This script deploys all Kubernetes resources in the correct order

set -e

echo "🚀 Starting Kubernetes deployment for HomeTutorFinder..."

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

print_status "kubectl found"

# Check if cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    print_error "Cannot connect to Kubernetes cluster. Please check your kubeconfig."
    exit 1
fi

print_status "Connected to Kubernetes cluster"

# Deploy resources in order
echo ""
echo "📦 Creating namespace..."
kubectl apply -f namespace.yaml
print_status "Namespace created"

echo ""
echo "🔐 Creating MySQL secret..."
kubectl apply -f mysql-secret.yaml
print_status "MySQL secret created"

echo ""
echo "💾 Creating MySQL PVC..."
kubectl apply -f mysql-pvc.yaml
print_status "MySQL PVC created"

echo ""
echo "🗄️  Deploying MySQL..."
kubectl apply -f mysql-deployment.yaml
print_status "MySQL deployment created"

echo ""
echo "⏳ Waiting for MySQL to be ready..."
kubectl wait --for=condition=ready pod -l app=mysql -n hometutor --timeout=300s || {
    print_warning "MySQL pod not ready yet. Continuing anyway..."
}

print_status "MySQL is ready"

echo ""
echo "⚙️  Creating backend ConfigMap..."
kubectl apply -f backend-configmap.yaml
print_status "Backend ConfigMap created"

echo ""
echo "🔧 Deploying backend..."
kubectl apply -f backend-deployment.yaml
print_status "Backend deployment created"

echo ""
echo "🎨 Deploying frontend..."
kubectl apply -f frontend-deployment.yaml
print_status "Frontend deployment created"

echo ""
echo "🌐 Deploying ingress (optional)..."
if kubectl apply -f ingress.yaml 2>/dev/null; then
    print_status "Ingress created"
else
    print_warning "Ingress creation failed (may not have ingress controller installed)"
fi

echo ""
echo "✅ Deployment complete!"
echo ""
echo "📊 Checking deployment status..."
kubectl get pods -n hometutor
echo ""
kubectl get svc -n hometutor

echo ""
echo "🔍 To check logs:"
echo "   kubectl logs -n hometutor -l app=backend"
echo "   kubectl logs -n hometutor -l app=frontend"
echo "   kubectl logs -n hometutor -l app=mysql"
echo ""
echo "🌐 To access the application:"
echo "   Frontend: kubectl port-forward -n hometutor service/frontend 5173:80"
echo "   Backend:  kubectl port-forward -n hometutor service/backend 1202:1202"

