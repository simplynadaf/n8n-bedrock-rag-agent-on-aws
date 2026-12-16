#!/usr/bin/env bash
# Creates everything the RAG agent needs: a private S3 bucket with the demo docs,
# one least privilege IAM user, and its access key (saved to a chmod 600 file).
set -euo pipefail
REGION="${AWS_REGION:-us-east-1}"
USER_NAME="n8n-rag-agent"
POLICY_NAME="n8n-rag-agent-least-privilege"
STATE="/tmp/n8n-rag-demo.env"
cd "$(dirname "$0")/.."

ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
BUCKET="n8n-rag-docs-$(openssl rand -hex 4)"

echo "==> Creating private bucket $BUCKET"
aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" >/dev/null
aws s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

echo "==> Uploading demo docs to s3://$BUCKET/docs/"
aws s3 cp demo-docs/ "s3://$BUCKET/docs/" --recursive --content-type text/markdown --only-show-errors
aws s3 ls "s3://$BUCKET/docs/" | awk '{print "    " $4}'

echo "==> Creating IAM user $USER_NAME with one scoped policy"
sed -e "s/__BUCKET__/$BUCKET/g" -e "s/__ACCOUNT__/$ACCOUNT/g" iam/rag-agent-policy.template.json > /tmp/n8n-rag-policy.json
POLICY_ARN=$(aws iam create-policy --policy-name "$POLICY_NAME" --policy-document file:///tmp/n8n-rag-policy.json --query Policy.Arn --output text)
aws iam create-user --user-name "$USER_NAME" --tags Key=demo,Value=n8n-rag >/dev/null
aws iam attach-user-policy --user-name "$USER_NAME" --policy-arn "$POLICY_ARN"
echo "    allowed: s3 list/get on docs/ only, Nova Pro + Titan Embeddings V2 only"

read -r KEY_ID SECRET < <(aws iam create-access-key --user-name "$USER_NAME" --query 'AccessKey.[AccessKeyId,SecretAccessKey]' --output text)
umask 077
cat > "$STATE" <<STATE_EOF
BUCKET=$BUCKET
AWS_ACCESS_KEY_ID=$KEY_ID
AWS_SECRET_ACCESS_KEY=$SECRET
STATE_EOF
echo "==> Access key ${KEY_ID:0:4}...${KEY_ID: -4} saved to $STATE (only you can read it)"
echo "==> Done. Bucket: $BUCKET"
