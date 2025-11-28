# Build Docker Images for Kubernetes Deployment (PowerShell)
# This script builds the backend and frontend Docker images

$ErrorActionPreference = "Stop"

Write-Host "🐳 Building Docker images for HomeTutorFinder..." -ForegroundColor Cyan

# Check if Docker is available
try {
    $null = Get-Command docker -ErrorAction Stop
    Write-Host "✓ Docker found" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker is not installed. Please install Docker first." -ForegroundColor Red
    exit 1
}

# Check if we're using minikube
try {
    $null = Get-Command minikube -ErrorAction Stop
    $minikubeStatus = minikube status 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "⚠ Minikube detected. Using minikube's Docker daemon..." -ForegroundColor Yellow
        minikube docker-env | Invoke-Expression
        Write-Host "✓ Using minikube Docker daemon" -ForegroundColor Green
    }
} catch {
    # Minikube not available or not running, continue with regular Docker
}

# Get the project root directory (parent of k8s directory)
$ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $ScriptPath

Write-Host ""
Write-Host "📦 Building backend image..." -ForegroundColor Yellow
Set-Location "$ProjectRoot\backend"
docker build -f backend.Dockerfile -t hometutor-backend:latest .
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Backend image built: hometutor-backend:latest" -ForegroundColor Green
} else {
    Write-Host "✗ Backend image build failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "📦 Building frontend image..." -ForegroundColor Yellow
Set-Location "$ProjectRoot\frontend"
docker build -f frontend.Dockerfile -t hometutor-frontend:latest .
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Frontend image built: hometutor-frontend:latest" -ForegroundColor Green
} else {
    Write-Host "✗ Frontend image build failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "✅ All images built successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Built images:" -ForegroundColor Cyan
docker images | Select-String "hometutor"

