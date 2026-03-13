# ============================================================
# CTSE Lab 7 - Azure Microservices Deployment
# SE4010 | Run each block step by step in PowerShell
# ============================================================

# ---------- VARIABLES (change if names are taken) ----------
$RESOURCE_GROUP = "microservices-rg"
$LOCATION       = "eastus"
$ACR_NAME       = "sliitmicroregistry"
$ENV_NAME       = "micro-env"
$APP_NAME       = "gateway"
$IMAGE_TAG      = "$ACR_NAME.azurecr.io/gateway:v1"

# ===========================================================
# TASK 1 - Login to Azure
# ===========================================================
az login
az account show

# ===========================================================
# TASK 2 - Create Resource Group & Container Registry
# ===========================================================
az group create --name $RESOURCE_GROUP --location $LOCATION

az acr create `
  --resource-group $RESOURCE_GROUP `
  --name $ACR_NAME `
  --sku Basic

az acr login --name $ACR_NAME

# ===========================================================
# TASK 3 - Build & Push Docker Image
# ===========================================================
docker build -t $IMAGE_TAG ./gateway

docker images | Select-String "gateway"

docker push $IMAGE_TAG

az acr repository list --name $ACR_NAME --output table
az acr repository show-tags --name $ACR_NAME --repository gateway --output table

# ===========================================================
# TASK 4 - Deploy Container App
# ===========================================================
az provider register --namespace Microsoft.App --wait
az provider register --namespace Microsoft.OperationalInsights --wait

az containerapp env create `
  --name $ENV_NAME `
  --resource-group $RESOURCE_GROUP `
  --location $LOCATION

az acr update -n $ACR_NAME --admin-enabled true

# Save credentials to variables
$ACR_USER = az acr credential show --name $ACR_NAME --query username --output tsv
$ACR_PASS = az acr credential show --name $ACR_NAME --query "passwords[0].value" --output tsv

az containerapp create `
  --name $APP_NAME `
  --resource-group $RESOURCE_GROUP `
  --environment $ENV_NAME `
  --image $IMAGE_TAG `
  --target-port 3000 `
  --ingress external `
  --registry-server "$ACR_NAME.azurecr.io" `
  --registry-username $ACR_USER `
  --registry-password $ACR_PASS

# Get the public URL
$GATEWAY_URL = az containerapp show `
  --name $APP_NAME `
  --resource-group $RESOURCE_GROUP `
  --query properties.configuration.ingress.fqdn `
  --output tsv

Write-Host "Gateway URL: https://$GATEWAY_URL"
Write-Host "Health check: https://$GATEWAY_URL/health"

# ===========================================================
# TASK 5 - Deploy Static Web App
# ===========================================================
# Replace <your-username>/<your-repo> with your GitHub repo
az staticwebapp create `
  --name sliit-frontend-app `
  --resource-group $RESOURCE_GROUP `
  --location eastus2 `
  --source https://github.com/ImethmaKariyawasam/CTSE-lab7 `
  --branch main `
  --app-location "/frontend" `
  --output-location ""

az staticwebapp show `
  --name sliit-frontend-app `
  --resource-group $RESOURCE_GROUP `
  --query defaultHostname `
  --output tsv

# ===========================================================
# TASK 6 - Verify
# ===========================================================
az resource list --resource-group $RESOURCE_GROUP --output table

az containerapp logs show `
  --name $APP_NAME `
  --resource-group $RESOURCE_GROUP `
  --follow $false

# ===========================================================
# CLEANUP (run AFTER taking screenshots)
# ===========================================================
# az group delete --name $RESOURCE_GROUP --yes
