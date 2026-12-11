# Three Flask Services – AWS DevSecOps Task

This starter application contains three independently containerized Flask APIs:
- User Service: port 5001, SQLite file `/data/users.db`
- Product Service: port 5002, SQLite file `/data/products.db`
- Order Service: port 5003, SQLite file `/data/orders.db`

Each service includes its own `app.py`, `requirements.txt`, `Dockerfile`, and `.dockerignore`.
The containers run as a non-root user and use Gunicorn. SQLite data is stored in Docker named
volumes so you can demonstrate backup and restore. This is a learning/demo starter, not a
production business application: add authentication/authorization, input constraints,
database migrations, TLS, and a managed database before production use.

## Run all three locally

Requirements: Docker Engine and Docker Compose plugin.

```bash
docker compose up --build -d
docker compose ps
```

Health checks:
```bash
curl http://localhost:5001/health
curl http://localhost:5002/health
curl http://localhost:5003/health
```

Create sample records:
```bash
curl -X POST http://localhost:5001/api/users -H "Content-Type: application/json" -d '{"name":"Asha","email":"asha@example.com"}'
curl -X POST http://localhost:5002/api/products -H "Content-Type: application/json" -d '{"name":"Keyboard","price":799.0,"stock":20}'
curl -X POST http://localhost:5003/api/orders -H "Content-Type: application/json" -d '{"user_id":1,"product_id":1,"quantity":2,"status":"created"}'
```

List records:
```bash
curl http://localhost:5001/api/users
curl http://localhost:5002/api/products
curl http://localhost:5003/api/orders
```

Stop containers without deleting persistent data:
```bash
docker compose down
```

Remove containers AND persistent data (destructive; use only in a test environment):
```bash
docker compose down -v
```

## Build one service separately

```bash
docker build -t user-service:dev ./user-service
docker run --rm -p 5001:5001 -v user-data:/data user-service:dev
```

Repeat with `product-service` (port 5002) or `order-service` (port 5003).

## Suggested DevSecOps integration

1. Run unit/API tests and dependency checks for each service.
2. Scan source/dependencies and Docker images with the security tools in your assignment (for example, Trivy).
3. Build and tag immutable images; publish only approved images to ECR.
4. Deploy through Ansible using a least-privilege deployment identity.
5. Keep secrets outside Git; retrieve runtime secrets from AWS Secrets Manager or SSM Parameter Store.
6. Back up the named volumes (or move the demo data to a managed database and use its backup features).
7. Test restoration in an isolated environment and document RPO/RTO.
8. Keep the previous image tag available for a controlled rollback.

The assignment PDF mentions GitLab CI/CD. If your instructor has approved GitHub Actions instead,
use GitHub Actions for the pipeline while retaining the same security gates and deployment approvals.
