# CTSE-lab7

SE4010 – Current Trends in Software Engineering | Azure Microservices Deployment Lab

## Overview

Containerized microservices application deployed on Microsoft Azure using Azure Container Apps and Azure Static Web Apps.

## Architecture

```
Client (Browser)
      ↓
Azure Static Web App (Frontend)
      ↓
Azure Container App (Gateway :3000)
      ↓
  Orders | Inventory | Billing
```

## Project Structure

```
├── gateway/          # Node.js API Gateway (Express)
│   ├── server.js
│   ├── package.json
│   └── Dockerfile
├── frontend/         # Static Web App (HTML Dashboard)
│   └── index.html
└── azure-deploy.ps1  # Full deployment script
```

## Services

| Service | Tech | Port |
|---------|------|------|
| API Gateway | Node.js + Express | 3000 |
| Frontend | HTML / Azure Static Web App | - |
| Container Registry | Azure ACR | - |

## Deployment

```powershell
# 1. Login
az login

# 2. Create infrastructure
az group create --name microservices-rg --location eastus
az acr create --resource-group microservices-rg --name sliitmicroregistry --sku Basic

# 3. Build & push image
docker build -t sliitmicroregistry.azurecr.io/gateway:v1 ./gateway
docker push sliitmicroregistry.azurecr.io/gateway:v1

# 4. Deploy container app
az containerapp env create --name micro-env --resource-group microservices-rg --location eastus
az containerapp create --name gateway --resource-group microservices-rg --environment micro-env --image sliitmicroregistry.azurecr.io/gateway:v1 --target-port 3000 --ingress external ...

# 5. Deploy frontend
az staticwebapp create --name sliit-frontend-app --resource-group microservices-rg ...
```

See `azure-deploy.ps1` for the full deployment script.

## Endpoints

- `GET /` — Gateway info
- `GET /health` — Health check → `{ "status": "ok" }`
- `GET /api/orders` — Routes to Order Service
- `GET /api/inventory` — Routes to Inventory Service
- `GET /api/billing` — Routes to Billing Service
