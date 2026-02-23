#!/bin/bash
set -eo pipefail
ENV=$1
CONFIG=$2
REGION=us-east-1
FUNCTION=$(aws cloudformation describe-stack-resource --stack-name DeployMigrationInstances --logical-resource-id DeployMigrationInstances --query 'StackResourceDetail.PhysicalResourceId' --output text --profile ${ENV} --region ${REGION})

aws lambda invoke --function-name $FUNCTION --payload file://${CONFIG} out.json --profile ${ENV} --region $REGION
cat out.json
echo ""
