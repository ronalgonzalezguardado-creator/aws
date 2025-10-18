#!/usr/bin/env bash
set -euo pipefail

BRANCH=$(git branch --show-current)

case $BRANCH in
  dev) ENV=dev ;;
  qa) ENV=qa ;;
  main) ENV=prod ;;
  *) echo "Unknown branch $BRANCH"; exit 1 ;;
esac

REGION=us-east-1
PARAM_FILE="modules/vpc/parameters/${ENV}.${REGION}.json"

# Verificar que existe el archivo de parámetros
if [ ! -f "$PARAM_FILE" ]; then
  echo "Error: Parameter file not found: $PARAM_FILE"
  exit 1
fi

echo "Deploying VPC for environment: $ENV"
echo "Using parameter file: $PARAM_FILE"

aws configure set region $REGION

# Convertir el JSON de parámetros al formato que espera CloudFormation
PARAMS=$(jq -r '.Parameters | to_entries | map("\(.key)=\(.value)") | join(" ")' "$PARAM_FILE")

aws cloudformation deploy \
  --stack-name acme-${ENV}-vpc \
  --template-file modules/vpc/templates/template.yaml \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides $PARAMS

echo "Deployment completed for stack: acme-${ENV}-vpc"