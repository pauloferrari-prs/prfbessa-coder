#!/usr/bin/env bash
set -euo pipefail

STACK_NAME="lab-trend-cspm-network"
TEMPLATE_FILE="template-lab-trend-cspm-vpc.yaml"
REGION="${AWS_REGION:-us-east-1}"

aws cloudformation validate-template \
  --region "$REGION" \
  --template-body "file://$TEMPLATE_FILE"

aws cloudformation deploy \
  --region "$REGION" \
  --stack-name "$STACK_NAME" \
  --template-file "$TEMPLATE_FILE" \
  --parameter-overrides \
    VpcName=lab-trend-cspm \
    VpcCidr=10.10.0.0/25

aws cloudformation describe-stacks \
  --region "$REGION" \
  --stack-name "$STACK_NAME" \
  --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
  --output table
