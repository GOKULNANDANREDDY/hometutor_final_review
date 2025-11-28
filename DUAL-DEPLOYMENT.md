# Dual Deployment Guide - Docker Compose + Kubernetes

This project supports running both **Docker Compose** and **Kubernetes** simultaneously. This is useful for:
- Development with Docker Compose (faster iteration)
- Production-like testing with Kubernetes
- Comparing both environments
- Having backup access methods

## 🐳 Docker Compose Setup

### Status
- **MySQL**: Running on port `3307`
- **Backend**: Running on port `1203` (mapped from container port 1202)
- **Frontend**: Running on port `5173`

### Access Points
```
Frontend: http://localhost:5173
Backend:  http://localhost:1203
MySQL:    localhost:3307
```

### Commands
```powershell
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f

# Rebuild and restart
docker-compose up -d --build
```

## ☸️ Kubernetes Setup

### Status
- **MySQL**: Running in cluster (internal only)
- **Backend**: NodePort on `30120`
- **Frontend**: NodePort on `30080`

### Access Points
```
Frontend: http://localhost:30080
Backend:  http://localhost:30120/api
```

### Commands
```powershell
# Check status
kubectl get pods -n hometutor
kubectl get svc -n hometutor

# View logs
kubectl logs -n hometutor -l app=backend
kubectl logs -n hometutor -l app=frontend

# Restart services
kubectl rollout restart deployment/backend -n hometutor
kubectl rollout restart deployment/frontend -n hometutor
```

## 🔄 Port Configuration

### Why Different Ports?

| Service | Docker Compose | Kubernetes | Reason |
|---------|---------------|------------|--------|
| MySQL | 3307 | Internal only | Avoid conflict with Windows MySQL (3306) |
| Backend | 1203 | 30120 | Avoid conflict with Kubernetes port-forward (1202) |
| Frontend | 5173 | 30080 | Different access methods |

### Port Usage Summary

**Docker Compose:**
- `3307` → MySQL
- `1203` → Backend API
- `5173` → Frontend UI

**Kubernetes:**
- `30080` → Frontend UI (NodePort)
- `30120` → Backend API (NodePort)
- Internal → MySQL (ClusterIP)

## 🚀 Quick Start

### Start Both Environments

```powershell
# Start Docker Compose
docker-compose up -d

# Verify Kubernetes (should already be running)
kubectl get pods -n hometutor
```

### Access Applications

**Option 1: Docker Compose**
- Frontend: http://localhost:5173
- Backend: http://localhost:1203

**Option 2: Kubernetes**
- Frontend: http://localhost:30080
- Backend: http://localhost:30120/api

## 🔧 Development Workflow

### Using Docker Compose for Development

1. **Make code changes**
2. **Rebuild and restart:**
   ```powershell
   docker-compose up -d --build
   ```
3. **Test at:** http://localhost:5173

### Using Kubernetes for Production Testing

1. **Build images:**
   ```powershell
   docker-compose build backend frontend
   docker tag hometutorfinder-backend hometutor-backend:latest
   docker tag hometutorfinder-frontend hometutor-frontend:latest
   ```

2. **Deploy to Kubernetes:**
   ```powershell
   cd k8s
   kubectl rollout restart deployment/backend deployment/frontend -n hometutor
   ```

3. **Test at:** http://localhost:30080

## 📊 Monitoring Both Environments

### Docker Compose Status
```powershell
docker-compose ps
docker-compose logs -f backend
docker-compose logs -f frontend
```

### Kubernetes Status
```powershell
kubectl get all -n hometutor
kubectl logs -n hometutor -l app=backend --tail=50
kubectl logs -n hometutor -l app=frontend --tail=50
```

## 🔍 Troubleshooting

### Port Conflicts

If you get port binding errors:

1. **Check what's using the port:**
   ```powershell
   netstat -ano | findstr ":1203 :5173 :30080 :30120"
   ```

2. **Stop conflicting services:**
   - Docker Compose: `docker-compose down`
   - Kubernetes: `kubectl scale deployment <name> -n hometutor --replicas=0`

### Database Conflicts

Both environments use separate databases:
- **Docker Compose**: Uses `db_data` volume (local)
- **Kubernetes**: Uses PersistentVolumeClaim (cluster storage)

They don't interfere with each other.

### Frontend API Configuration

**Docker Compose Frontend:**
- Uses `VITE_BACKEND_URL: http://localhost:1202` (but code uses relative `/api`)
- Actually connects to backend via Docker network

**Kubernetes Frontend:**
- Uses `http://localhost:30120` as API base
- Connects directly to backend NodePort

## 🎯 Use Cases

### Development (Docker Compose)
- ✅ Faster rebuild cycles
- ✅ Easier debugging
- ✅ Local file changes
- ✅ Quick testing

### Production Testing (Kubernetes)
- ✅ Production-like environment
- ✅ Load balancing (2 replicas)
- ✅ Service discovery
- ✅ Resource limits
- ✅ Health checks

## 🛑 Stopping Services

### Stop Docker Compose Only
```powershell
docker-compose down
```

### Stop Kubernetes Only
```powershell
kubectl scale deployment backend frontend mysql -n hometutor --replicas=0
```

### Stop Both
```powershell
docker-compose down
kubectl delete namespace hometutor
```

## 📝 Notes

- Both environments are **independent** - they don't share data
- You can run both simultaneously without conflicts
- Use Docker Compose for quick development iterations
- Use Kubernetes for production-like testing
- Frontend code is configured for Kubernetes (uses `http://localhost:30120`)
- Docker Compose frontend will need API configuration adjustment if you want to use it

## 🔄 Syncing Changes

When you make code changes and want to update both:

```powershell
# 1. Build with Docker Compose
docker-compose build backend frontend

# 2. Tag for Kubernetes
docker tag hometutorfinder-backend hometutor-backend:latest
docker tag hometutorfinder-frontend hometutor-frontend:latest

# 3. Restart Docker Compose
docker-compose up -d

# 4. Restart Kubernetes
cd k8s
kubectl rollout restart deployment/backend deployment/frontend -n hometutor
```

---

**Happy coding with both environments! 🚀**

