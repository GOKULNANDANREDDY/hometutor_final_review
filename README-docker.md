# Docker Compose: Home Tutor

This `docker-compose.yml` runs the application stack locally:

- `db` (MySQL 8) on container port 3306 (host mapped to 3307 to avoid collisions)
- `backend` (Spring Boot) on port 1202
- `frontend` (React / Vite built then served by nginx) on port 5173

## How to run

1. Build and start the stack:

```powershell
# build and start (foreground)
docker compose up --build

# build and start in background
docker compose up --build -d
```

2. Open a web browser:

- Frontend: http://localhost:5173
- Backend: http://localhost:1202

## Notes

- The DB user/password and database name are configured in `docker-compose.yml` and injected to the Spring Boot container using environment variables that override the `application.properties` values.
- For production, consider using secrets, a proper reverse proxy, TLS, and hardened container images.
 - If port 1202 is already in use on your host (for example you run the backend locally), you have options:
	 - Stop the local backend (free the port) and use the default mapping (host 1202 -> container 1202), or
	 - Update `docker-compose.yml` to map the backend container to another host port (e.g., `1203:1202`) and update the frontend `API_BASE` accordingly.
	 - Example to change mapping and rebuild:
		 ```powershell
		 # Edit docker-compose.yml to change ports mapping for backend
		 docker compose up --build -d
		 ```
