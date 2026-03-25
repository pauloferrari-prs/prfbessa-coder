#!/usr/bin/env bash
set -euo pipefail

REGION="${AWS_REGION:-us-east-1}"
STACK_NAME="${STACK_NAME:-lab-trend-cspm-sg}"
TEMPLATE_FILE="${TEMPLATE_FILE:-template-lab-trend-cspm-sg.yaml}"
VPC_ID="${VPC_ID:-vpc-0daf87ba7c45310e1}"
GROUP_NAME="${GROUP_NAME:-lab-trend-cspm-sg}"
NAME_TAG="${NAME_TAG:-sg-lab-trend-cspm}"
ADMIN_CIDR="${ADMIN_CIDR:-}"

if [[ -z "$ADMIN_CIDR" ]]; then
  echo "Erro: defina ADMIN_CIDR antes de executar. Exemplo:"
  echo "export ADMIN_CIDR=\"$(curl -s https://checkip.amazonaws.com)/32\""
  exit 1
fi

aws cloudformation validate-template \
  --region "$REGION" \
  --template-body "file://$TEMPLATE_FILE"

aws cloudformation deploy \
  --region "$REGION" \
  --stack-name "$STACK_NAME" \
  --template-file "$TEMPLATE_FILE" \
  --parameter-overrides \
    VpcId="$VPC_ID" \
    GroupName="$GROUP_NAME" \
    NameTag="$NAME_TAG" \
    AdminCidr="$ADMIN_CIDR"

aws cloudformation describe-stacks \
  --region "$REGION" \
  --stack-name "$STACK_NAME" \
  --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
  --output table
