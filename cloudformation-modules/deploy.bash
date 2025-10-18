#!/usr/bin/env bash
set -euo pipefail

BRANCH=$(git branch --show-current)

case $BRANCH in
  dev) ENV=dev ;;
  qa) ENV=qa ;;
  main) ENV=prod ;;
  *) echo "Unknown branch $BRANCH"; exit 1 ;;
esac

if [ "$ENV" = "prod" ]; then
  AZ_COUNT=3
  NAT_PER_AZ=true
  PUBLIC_CIDRS="10.0.0.0/24,10.0.1.0/24,10.0.2.0/24"
  PRIVATE_CIDRS="10.0.100.0/24,10.0.101.0/24,10.0.102.0/24"
else
  AZ_COUNT=2
  NAT_PER_AZ=false
  PUBLIC_CIDRS="10.0.0.0/24,10.0.1.0/24"
  PRIVATE_CIDRS="10.0.100.0/24,10.0.101.0/24"
fi

aws configure set region us-east-1

aws cloudformation deploy \
  --stack-name acme-${ENV}-vpc \
  --template-file modules/vpc/template.yaml \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides \
    Project=acme Env=${ENV} VpcCidr=10.0.0.0/16 AzCount=${AZ_COUNT} \
    PublicSubnetCidrs="${PUBLIC_CIDRS}" \
    PrivateSubnetCidrs="${PRIVATE_CIDRS}" \
    NatPerAz=${NAT_PER_AZ} \
    EnableEndpointsS3Dynamo=true EnableDnsHostnames=true EnableDnsSupport=true \
    AdditionalTags=""