#!/usr/bin/env bash
# Redeploy CargoGuard to Azure after a code change. No GitHub needed.
# Usage:  ./deploy.sh
set -euo pipefail

RG="cargoguard-rg"
ACR="cargoguardacr6804"
APP="cargoguard"
IMAGE="$ACR.azurecr.io/cargoguard:latest"

echo "==> Building image in Azure (ACR)..."
az acr build --registry "$ACR" -g "$RG" --image cargoguard:latest --file Dockerfile . -o none

echo "==> Rolling out new revision..."
az containerapp update -n "$APP" -g "$RG" --image "$IMAGE" -o none

URL="https://$(az containerapp show -n "$APP" -g "$RG" --query 'properties.configuration.ingress.fqdn' -o tsv)/"
echo "==> Live at: $URL"
