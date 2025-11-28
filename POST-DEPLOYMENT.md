# Post-Deployment Guide - HomeTutorFinder Kubernetes

## ✅ Deployment Status

After completing the manual deployment steps, your application is now running in Kubernetes!

### Current Status

- **MySQL**: Running and ready
- **Backend**: 2/2 pods running (images from Docker Compose)
- **Frontend**: 2/2 pods running (images from Docker Compose)
- **Services**: All services configured and accessible

## 🌐 Access Your Application

### Frontend (Primary Access Method)
```
http://localhost:30080
```
**No port forwarding needed!** The frontend is exposed via NodePort.

### Alternative Access Methods

**Option 1: Port Forwarding (if NodePort doesn't work)**
```powershell
kubectl port-forward -n hometutor service/frontend 5173:80
```
Then access: `http://localhost:5173`

**Option 2: Backend API Direct Access**
```powershell
kubectl port-forward -n hometutor service/backend 1202:1202
```
Then access: `http://localhost:1202`

## 🔍 Verify Deployment

### Check Pod Status
```powershell
kubectl get pods -n hometutor
```

All pods should show `READY 1/1` and `STATUS Running`.

### Check Services
```powershell
kubectl get svc -n hometutor
```

### View Logs

**Backend Logs:**
```powershell
kubectl logs -n hometutor -l app=backend --tail=50
```

**Frontend Logs:**
```powershell
kubectl logs -n hometutor -l app=frontend --tail=50
```

**MySQL Logs:**
```powershell
kubectl logs -n hometutor -l app=mysql --tail=50
```

## 🧪 Test the Application

1. **Open Browser**: Navigate to `http://localhost:30080`

2. **Test Registration**: Try creating a new account

3. **Test Login**: Use the admin credentials:
   - Email: `admin@example.com`
   - Password: `adminpass`

4. **Test API**: The frontend should be able to communicate with the backend through the `/api` proxy

## 🔄 Update Deployment (After Code Changes)

When you make code changes, follow these steps:

### Quick Update Process

```powershell
# 1. Build new images with Docker Compose
docker-compose build backend frontend

# 2. Tag images for Kubernetes
docker tag hometutorfinder-backend hometutor-backend:latest
docker tag hometutorfinder-frontend hometutor-frontend:latest

# 3. Restart deployments to use new images
cd k8s
kubectl rollout restart deployment/backend deployment/frontend -n hometutor

# 4. Wait for rollout to complete
kubectl rollout status deployment/backend -n hometutor
kubectl rollout status deployment/frontend -n hometutor
```

### Or Use the Automated Script

```powershell
.\deploy-compose-to-k8s.ps1
```

## 🛠️ Troubleshooting

### Pods Not Starting

```powershell
# Check pod details
kubectl describe pod <pod-name> -n hometutor

# Check events
kubectl get events -n hometutor --sort-by='.lastTimestamp'
```

### Backend Can't Connect to MySQL

```powershell
# Verify MySQL is running
kubectl get pods -n hometutor -l app=mysql

# Test connection from backend pod
kubectl exec -it -n hometutor <backend-pod-name> -- sh
# Inside pod: nc -zv mysql 3306
```

### Frontend Shows 404 Errors

- Check nginx configuration in frontend pod
- Verify API proxy is working: `curl http://localhost:30080/api/auth/login`
- Check frontend logs for errors

### Images Not Updating

```powershell
# Force pull new images
kubectl rollout restart deployment/backend deployment/frontend -n hometutor

# Delete old pods to force recreation
kubectl delete pods -n hometutor -l app=backend
kubectl delete pods -n hometutor -l app=frontend
```

## 📊 Monitoring Commands

### Watch Pod Status
```powershell
kubectl get pods -n hometutor -w
```

### Watch Service Status
```powershell
kubectl get svc -n hometutor -w
```

### Resource Usage
```powershell
kubectl top pods -n hometutor
```

## 🗑️ Cleanup (If Needed)

### Remove All Resources
```powershell
kubectl delete namespace hometutor
```

### Remove Specific Resources
```powershell
kubectl delete deployment backend frontend mysql -n hometutor
kubectl delete svc backend frontend mysql -n hometutor
kubectl delete pvc mysql-pvc -n hometutor
kubectl delete secret mysql-secret -n hometutor
kubectl delete configmap backend-config -n hometutor
```

## 📝 Next Steps

1. ✅ **Application is running** - Access at `http://localhost:30080`
2. ✅ **Test all features** - Registration, Login, Dashboard
3. ✅ **Monitor logs** - Check for any errors
4. ✅ **Set up monitoring** - Consider adding Prometheus/Grafana
5. ✅ **Configure ingress** - For production, set up proper domain and TLS

## 🎉 Success!

Your HomeTutorFinder application is now successfully deployed to Kubernetes using images built from Docker Compose!

