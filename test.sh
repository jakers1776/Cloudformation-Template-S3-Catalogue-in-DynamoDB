#!/bin/bash
set -e

# Configuration
STACK_NAME="${1:-s3-catalog-stack}"
REGION="${2:-us-east-1}"

echo "🧪 Testing S3 Content Cataloger..."
echo ""

# Get bucket and table names from stack
BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query 'Stacks[0].Outputs[?OutputKey==`BucketName`].OutputValue' \
  --output text)

TABLE_NAME=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query 'Stacks[0].Outputs[?OutputKey==`TableName`].OutputValue' \
  --output text)

echo "Bucket: $BUCKET_NAME"
echo "Table: $TABLE_NAME"
echo ""

# Create test files
echo "📝 Creating test files..."
mkdir -p /tmp/s3-catalog-test
echo "Hello World - $(date)" > /tmp/s3-catalog-test/test1.txt
echo '{"message": "Test JSON file"}' > /tmp/s3-catalog-test/test2.json
echo "Sample data" > /tmp/s3-catalog-test/test3.csv

# Upload files
echo "⬆️  Uploading test files..."
aws s3 cp /tmp/s3-catalog-test/test1.txt s3://$BUCKET_NAME/ --region "$REGION"
aws s3 cp /tmp/s3-catalog-test/test2.json s3://$BUCKET_NAME/ --region "$REGION"
aws s3 cp /tmp/s3-catalog-test/test3.csv s3://$BUCKET_NAME/ --region "$REGION"

echo "⏳ Waiting for Lambda to process (5 seconds)..."
sleep 5

# Check DynamoDB
echo ""
echo "📊 Catalog contents:"
aws dynamodb scan \
  --table-name "$TABLE_NAME" \
  --region "$REGION" \
  --output table

# Clean up test files
rm -rf /tmp/s3-catalog-test

echo ""
echo "✅ Test complete!"
echo ""
echo "To view Lambda logs:"
echo "  aws logs tail /aws/lambda/$STACK_NAME-catalog-function --follow --region $REGION"