# S3 Content Cataloger

Automatically catalog S3 bucket contents in DynamoDB using AWS Lambda and CloudFormation.

## Architecture

This solution deploys:
- **S3 Bucket** - Stores your content with automatic event notifications
- **Lambda Function** - Catalogs objects on creation/deletion
- **DynamoDB Table** - Stores object metadata
- **IAM Role** - Provides necessary permissions

## Features

- ✅ Automatic cataloging on object upload
- ✅ Automatic removal on object deletion
- ✅ Captures metadata (size, content type, ETag, timestamps)
- ✅ Pay-per-request DynamoDB billing
- ✅ Secure S3 bucket configuration
- ✅ CloudWatch logging enabled

## Prerequisites

- AWS CLI installed and configured
- AWS account with appropriate permissions
- Basic understanding of CloudFormation

## Quick Start

### Deploy the Stack

```bash
aws cloudformation create-stack \
  --stack-name s3-catalog-stack \
  --template-body file://template.yaml \
  --capabilities CAPABILITY_NAMED_IAM \
  --region us-east-1
```

### Check Deployment Status

```bash
aws cloudformation describe-stacks \
  --stack-name s3-catalog-stack \
  --query 'Stacks[0].StackStatus'
```

### Get Stack Outputs

```bash
aws cloudformation describe-stacks \
  --stack-name s3-catalog-stack \
  --query 'Stacks[0].Outputs'
```

## Testing

### Upload a test file

```bash
# Get bucket name from stack outputs
BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name s3-catalog-stack \
  --query 'Stacks[0].Outputs[?OutputKey==`BucketName`].OutputValue' \
  --output text)

# Upload a file
echo "Hello World" > test.txt
aws s3 cp test.txt s3://$BUCKET_NAME/
```

### Check the catalog

```bash
# Get table name
TABLE_NAME=$(aws cloudformation describe-stacks \
  --stack-name s3-catalog-stack \
  --query 'Stacks[0].Outputs[?OutputKey==`TableName`].OutputValue' \
  --output text)

# Scan the table
aws dynamodb scan --table-name $TABLE_NAME
```

## DynamoDB Schema

| Attribute | Type | Description |
|-----------|------|-------------|
| objectKey | String (Hash Key) | S3 object key |
| bucket | String | S3 bucket name |
| size | Number | Object size in bytes |
| lastModified | String | ISO timestamp |
| contentType | String | MIME type |
| etag | String | Object ETag |
| catalogedAt | String | Cataloging timestamp |

## Customization

### Change Stack Name

Edit the stack name in deployment commands to match your naming convention:

```bash
aws cloudformation create-stack \
  --stack-name my-custom-name \
  --template-body file://template.yaml \
  --capabilities CAPABILITY_NAMED_IAM
```

### Modify Lambda Timeout

In `template.yaml`, adjust the timeout value:

```yaml
CatalogFunction:
  Type: AWS::Lambda::Function
  Properties:
    Timeout: 300  # Change to desired value (max 900)
```

### Add Additional Metadata

Modify the Lambda function code to capture more S3 object metadata:

```python
table.put_item(
    Item={
        'objectKey': key,
        'bucket': bucket,
        'size': record['s3']['object']['size'],
        'lastModified': response['LastModified'].isoformat(),
        'contentType': response.get('ContentType', 'unknown'),
        'etag': response['ETag'],
        'storageClass': response.get('StorageClass', 'STANDARD'),
        'catalogedAt': datetime.utcnow().isoformat()
    }
)
```

## Cleanup

Delete the stack and all resources:

```bash
# Empty the S3 bucket first
aws s3 rm s3://$BUCKET_NAME --recursive

# Delete the stack
aws cloudformation delete-stack --stack-name s3-catalog-stack
```

## Monitoring

View Lambda logs:

```bash
aws logs tail /aws/lambda/s3-catalog-stack-catalog-function --follow
```

Check Lambda metrics:

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/Lambda \
  --metric-name Invocations \
  --dimensions Name=FunctionName,Value=s3-catalog-stack-catalog-function \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Sum
```

## Cost Estimation

- **Lambda**: First 1M requests/month free, then $0.20 per 1M requests
- **DynamoDB**: Pay-per-request pricing (~$1.25 per million writes)
- **S3**: Standard storage pricing
- **CloudWatch Logs**: $0.50/GB ingested

For a bucket with 10,000 objects and moderate activity, expect <$5/month.

## Troubleshooting

### Lambda not triggering

Check Lambda permissions:
```bash
aws lambda get-policy --function-name s3-catalog-stack-catalog-function
```

### DynamoDB write errors

Verify IAM role permissions and check CloudWatch logs for detailed error messages.

### Stack creation fails

Common issues:
- Bucket name conflicts (must be globally unique)
- Missing IAM permissions
- Region-specific service availability

## Contributing

Contributions welcome! Please open an issue or submit a pull request.

## License

MIT License - feel free to use and modify as needed.

## Support

For issues or questions, please open a GitHub issue.