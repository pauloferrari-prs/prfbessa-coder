#!/usr/bin/env bash
set -euo pipefail

REGION="${AWS_REGION:-us-east-1}"
STACK_NAME="${STACK_NAME:-rds-lab-php-app-stack}"
TEMPLATE_FILE="${TEMPLATE_FILE:-template-rds-lab-php-app.yaml}"

# IMPORTANT:
# Amazon RDS in a VPC requires a DB subnet group with subnets in at least two AZs.
# Fill the two subnet IDs below with subnets from the SAME VPC and DIFFERENT AZs.
DB_SUBNET_ID_AZ1="${DB_SUBNET_ID_AZ1:-subnet-xxxxxxxxxxxxxxxxx}"
DB_SUBNET_ID_AZ2="${DB_SUBNET_ID_AZ2:-subnet-yyyyyyyyyyyyyyyyy}"
SECURITY_GROUP_ID="${SECURITY_GROUP_ID:-sg-0d2faa1f7bffb994f}"
DB_INSTANCE_IDENTIFIER="${DB_INSTANCE_IDENTIFIER:-db-lab-php-app-ec2}"
ENGINE_VERSION="${ENGINE_VERSION:-8.4.7}"
MASTER_USERNAME="${MASTER_USERNAME:-admin}"
MASTER_USER_PASSWORD="${MASTER_USER_PASSWORD:-OnE06gWzbVGm9V4IAXeu}"

if [[ "$DB_SUBNET_ID_AZ1" == "subnet-xxxxxxxxxxxxxxxxx" || "$DB_SUBNET_ID_AZ2" == "subnet-yyyyyyyyyyyyyyyyy" ]]; then
  echo "Erro: defina DB_SUBNET_ID_AZ1 e DB_SUBNET_ID_AZ2 com subnets reais em AZs diferentes."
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
    DbInstanceIdentifier="$DB_INSTANCE_IDENTIFIER" \
    EngineVersion="$ENGINE_VERSION" \
    MasterUsername="$MASTER_USERNAME" \
    MasterUserPassword="$MASTER_USER_PASSWORD" \
    SecurityGroupId="$SECURITY_GROUP_ID" \
    DBSubnetIdAz1="$DB_SUBNET_ID_AZ1" \
    DBSubnetIdAz2="$DB_SUBNET_ID_AZ2"

aws cloudformation describe-stacks \
  --region "$REGION" \
  --stack-name "$STACK_NAME" \
  --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
  --output table
