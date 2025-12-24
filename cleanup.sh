#!/bin/bash
set -e

# Configuration
STACK_NAME="${1:-s3-catalog-stack}"
REGION="${2:-us-east-1}"

echo "🧹 Cleaning up S3 Content Cataloger..."
echo "Stack Name: $STACK_NAME"
echo "Region: $REGION"
echo ""

# Get bucket name
BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query 'Stacks[0].Outputs[?OutputKey==`BucketName`].OutputValue' \
  --output text 2>/dev/null || echo "")

if [ -n "$BUCKET_NAME" ]; then
  echo "📦 Emptying S3 bucket: $BUCKET_NAME"
  aws s3 rm s3://$BUCKET_NAME --recursive --region "$REGION" 2>/dev/null || true
  echo "✅ Bucket emptied"
else
  echo "⚠️  Could not find bucket (stack may not exist)"
fi

echo ""
echo "🗑️  Deleting CloudFormation stack..."
aws cloudformation delete-stack \
  --stack-name "$STACK_NAME" \
  --region "$REGION"

echo "⏳ Waiting for stack deletion to complete..."
aws cloudformation wait stack-delete-complete \
  --stack-name "$STACK_NAME" \
  --region "$REGION"

echo "✅ Cleanup complete!"
echo ""
echo "All resources have been deleted."