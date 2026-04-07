#!/bin/bash
# Script to rebuild and deploy optimized agent version to filisha-builder-fair v2
# Run this after Azure CLI (`az`) is installed on your system

set -e

# Configuration
ACR_NAME="luechenscacr"
AGENT_NAME="filisha-builder-fair"
IMAGE_TAG="$(date +%Y%m%d%H%M)"
FOUNDRY_PROJECT_ENDPOINT="https://luechen-swedencentral-foundry.services.ai.azure.com/api/projects/luechen-sc-fdp-1"

echo "Building and deploying optimized agent ${AGENT_NAME}:${IMAGE_TAG}..."

# Step 1: Cloud build the image with correct platform
echo "Step 1: Building image in ACR..."
az acr build \
  --registry ${ACR_NAME} \
  --image ${AGENT_NAME}:${IMAGE_TAG} \
  --platform linux/amd64 \
  --file Dockerfile \
  .

# Step 2: Log the image URL for Azure CLI
IMAGE_URL="${ACR_NAME}.azurecr.io/${AGENT_NAME}:${IMAGE_TAG}"
echo "Step 2: Image built at: ${IMAGE_URL}"

# Step 3: Create agent version 2 with the new image
echo "Step 3: Creating agent version 2..."
az ai agent create \
  --name ${AGENT_NAME} \
  --project-endpoint ${FOUNDRY_PROJECT_ENDPOINT} \
  --image ${IMAGE_URL} \
  --cpu 1 \
  --memory 2Gi \
  --protocol responses:v1 \
  --env AZURE_AI_PROJECT_ENDPOINT="${FOUNDRY_PROJECT_ENDPOINT}" \
  --env AZURE_AI_MODEL_DEPLOYMENT_NAME="gpt-4o-mini" \
  --env BING_GROUNDING_CONNECTION_ID="/subscriptions/7b43cfa1-da92-48cc-865d-5499466b3b5c/resourceGroups/rg-luechen-swedencentral/providers/Microsoft.CognitiveServices/accounts/luechen-swedencentral-foundry/projects/luechen-sc-fdp-1/connections/aprilkbinggroundingyb02d8"

echo "Agent v2 deployment complete!"
echo "Verify with: az ai agent show --name ${AGENT_NAME} --project-endpoint ${FOUNDRY_PROJECT_ENDPOINT}"
