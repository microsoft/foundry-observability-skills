# PowerShell script to rebuild and deploy optimized agent version to filisha-builder-fair v2
# Run this after Azure CLI (`az`) is installed on your system

param(
    [string]$AcrName = "luechenscacr",
    [string]$AgentName = "filisha-builder-fair",
    [string]$ProjectEndpoint = "https://luechen-swedencentral-foundry.services.ai.azure.com/api/projects/luechen-sc-fdp-1"
)

$ImageTag = Get-Date -Format "yyyyMMddHHmm"
$ImageUrl = "$AcrName.azurecr.io/$AgentName`:$ImageTag"

Write-Host "Building and deploying optimized agent ${AgentName}:${ImageTag}..." -ForegroundColor Green

# Step 1: Cloud build the image with correct platform
Write-Host "Step 1: Building image in ACR..." -ForegroundColor Cyan
az acr build `
    --registry $AcrName `
    --image "${AgentName}:${ImageTag}" `
    --platform linux/amd64 `
    --file Dockerfile `
    .

if ($LASTEXITCODE -ne 0) {
    Write-Host "ACR build failed. Exiting." -ForegroundColor Red
    exit 1
}

Write-Host "Step 2: Image built at: $ImageUrl" -ForegroundColor Cyan

# Step 3: Create agent version 2 with the new image
# Note: az ai agent commands may require Azure CLI extension
# Install with: az extension add --name ai
Write-Host "Step 3: Creating agent version 2..." -ForegroundColor Cyan
az ai agent create `
    --name $AgentName `
    --project-endpoint $ProjectEndpoint `
    --image $ImageUrl `
    --cpu 1 `
    --memory 2Gi `
    --protocol responses:v1 `
    --env AZURE_AI_PROJECT_ENDPOINT="$ProjectEndpoint" `
    --env AZURE_AI_MODEL_DEPLOYMENT_NAME="gpt-4o-mini" `
    --env BING_GROUNDING_CONNECTION_ID="/subscriptions/7b43cfa1-da92-48cc-865d-5499466b3b5c/resourceGroups/rg-luechen-swedencentral/providers/Microsoft.CognitiveServices/accounts/luechen-swedencentral-foundry/projects/luechen-sc-fdp-1/connections/aprilkbinggroundingyb02d8"

Write-Host "Agent v2 deployment complete!" -ForegroundColor Green
Write-Host "Verify with: az ai agent show --name $AgentName --project-endpoint $ProjectEndpoint" -ForegroundColor Green
