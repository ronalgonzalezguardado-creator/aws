#!/usr/bin/env bash
set -euo pipefail

BRANCH=$(git branch --show-current)

case $BRANCH in
  dev) ENV=dev ;;
  qa) ENV=qa ;;
  main) ENV=prod ;;
  *) echo "Unknown branch $BRANCH"; exit 1 ;;
esac

aws configure set region us-east-1

STACK=acme-${ENV}-vpc

aws cloudformation delete-stack --stack-name "$STACK"
aws cloudformation wait stack-delete-complete --stack-name "$STACK"

echo "Stack $STACK deleted."