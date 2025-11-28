#!/bin/bash

# Build Docker Images for Kubernetes Deployment
# This script builds the backend and frontend Docker images

set -e

echo "🐳 Building Docker images for HomeTutorFinder..."

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Check if Docker is available
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi

print_status "Docker found"

# Check if we're using minikube
if command -v minikube &> /dev/null; then
    if minikube status &> /dev/null; then
        print_warning "Minikube detected. Using minikube's Docker daemon..."
        eval $(minikube docker-env)
        print_status "Using minikube Docker daemon"
    fi
fi

# Get the project root directory (parent of k8s directory)
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo ""
echo "📦 Building backend image..."
cd "$PROJECT_ROOT/backend"
docker build -f backend.Dockerfile -t hometutor-backend:latest .
print_status "Backend image built: hometutor-backend:latest"

echo ""
echo "📦 Building frontend image..."
cd "$PROJECT_ROOT/frontend"
docker build -f frontend.Dockerfile -t hometutor-frontend:latest .
print_status "Frontend image built: hometutor-frontend:latest"

echo ""
echo "✅ All images built successfully!"
echo ""
echo "📋 Built images:"
docker images | grep hometutor

