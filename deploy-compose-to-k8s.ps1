# Deploy Docker Compose to Kubernetes Script
# This script builds images using Docker Compose and deploys to Kubernetes

$ErrorActionPreference = "Stop"

Write-Host "🚀 Deploying Docker Compose to Kubernetes..." -ForegroundColor Cyan

# Check prerequisites
Write-Host ""
Write-Host "📋 Checking prerequisites..." -ForegroundColor Yellow

try {
    $null = Get-Command docker -ErrorAction Stop
    Write-Host "✓ Docker found" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker is not installed. Please install Docker first." -ForegroundColor Red
    exit 1
}

try {
    $null = Get-Command docker-compose -ErrorAction Stop
    Write-Host "✓ Docker Compose found" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker Compose is not installed. Please install Docker Compose first." -ForegroundColor Red
    exit 1
}

try {
    $null = Get-Command kubectl -ErrorAction Stop
    Write-Host "✓ kubectl found" -ForegroundColor Green
} catch {
    Write-Host "✗ kubectl is not installed. Please install kubectl first." -ForegroundColor Red
    exit 1
}

# Check Kubernetes cluster
try {
    $null = kubectl cluster-info 2>&1
    Write-Host "✓ Connected to Kubernetes cluster" -ForegroundColor Green
} catch {
    Write-Host "✗ Cannot connect to Kubernetes cluster. Please check your kubeconfig." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "🐳 Step 1: Building Docker images using Docker Compose..." -ForegroundColor Cyan

# Build images using Docker Compose (without starting containers)
Write-Host "Building backend image..." -ForegroundColor Yellow
docker-compose build backend
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Backend image build failed" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Backend image built" -ForegroundColor Green

Write-Host "Building frontend image..." -ForegroundColor Yellow
docker-compose build frontend
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Frontend image build failed" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Frontend image built" -ForegroundColor Green

# Tag images for Kubernetes (Docker Compose uses project name prefix)
Write-Host ""
Write-Host "🏷️  Step 2: Tagging images for Kubernetes..." -ForegroundColor Cyan

$backendImage = docker-compose config --images backend 2>&1 | Select-String -Pattern "backend" | ForEach-Object { $_.Line.Trim() }
$frontendImage = docker-compose config --images frontend 2>&1 | Select-String -Pattern "frontend" | ForEach-Object { $_.Line.Trim() }

Write-Host "Backend image: $backendImage" -ForegroundColor Gray
Write-Host "Frontend image: $frontendImage" -ForegroundColor Gray

# Get actual image names from Docker
$backendImageName = "hometutorfinder-backend"
$frontendImageName = "hometutorfinder-frontend"

# Check if images exist
$backendExists = docker images $backendImageName --format "{{.Repository}}" 2>&1
$frontendExists = docker images $frontendImageName --format "{{.Repository}}" 2>&1

if ($backendExists -and $backendExists -ne "") {
    docker tag "$backendImageName:latest" hometutor-backend:latest
    Write-Host "✓ Backend image tagged: hometutor-backend:latest" -ForegroundColor Green
} else {
    Write-Host "⚠ Backend image not found, using existing hometutor-backend:latest" -ForegroundColor Yellow
}

if ($frontendExists -and $frontendExists -ne "") {
    docker tag "$frontendImageName:latest" hometutor-frontend:latest
    Write-Host "✓ Frontend image tagged: hometutor-frontend:latest" -ForegroundColor Green
} else {
    Write-Host "⚠ Frontend image not found, using existing hometutor-frontend:latest" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "☸️  Step 3: Deploying to Kubernetes..." -ForegroundColor Cyan

# Change to k8s directory
$k8sDir = Join-Path $PSScriptRoot "k8s"
if (-not (Test-Path $k8sDir)) {
    Write-Host "✗ k8s directory not found" -ForegroundColor Red
    exit 1
}

Set-Location $k8sDir

# Deploy using the existing deployment script
Write-Host "Running Kubernetes deployment..." -ForegroundColor Yellow
& .\deploy.ps1

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Kubernetes deployment failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✅ Deployment complete!" -ForegroundColor Green
Write-Host ""
Write-Host "📊 Deployment status:" -ForegroundColor Cyan
kubectl get pods -n hometutor
Write-Host ""
kubectl get svc -n hometutor

Write-Host ""
Write-Host "🌐 Access the application:" -ForegroundColor Cyan
Write-Host "   Frontend: http://localhost:30080 (NodePort)" -ForegroundColor White
Write-Host "   Or use: kubectl port-forward -n hometutor service/frontend 5173:80" -ForegroundColor White
Write-Host ""
Write-Host "   Backend: kubectl port-forward -n hometutor service/backend 1202:1202" -ForegroundColor White

