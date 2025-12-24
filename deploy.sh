#!/bin/bash
set -e

# Configuration
STACK_NAME="${1:-s3-catalog-stack}"
REGION="${2:-us-east-1}"

echo "🚀 Deploying S3 Content Cataloger..."
echo "Stack Name: $STACK_NAME"
echo "Region: $REGION"
echo ""

# Deploy the stack
aws cloudformation create-stack \
  --stack-name "$STACK_NAME" \
  --template-body file://template.yaml \
  --capabilities CAPABILITY_NAMED_IAM \
  --region "$REGION"

echo "⏳ Waiting for stack creation to complete..."
aws cloudformation wait stack-create-complete \
  --stack-name "$STACK_NAME" \
  --region "$REGION"

echo "✅ Stack created successfully!"
echo ""

# Get outputs
echo "📋 Stack Outputs:"
aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
  --output table

echo ""
echo "🎉 Deployment complete!"
echo ""
echo "Next steps:"
echo "  1. Upload files to test: ./scripts/test.sh $STACK_NAME"
echo "  2. View logs: aws logs tail /aws/lambda/$STACK_NAME-catalog-function --follow"
echo "  3. Clean up: ./scripts/cleanup.sh $STACK_NAME"