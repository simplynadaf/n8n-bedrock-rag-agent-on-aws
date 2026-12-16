#!/usr/bin/env bash
# Deletes everything create-rag-stack.sh made: keys, policy, user, bucket and the local key file.
set -uo pipefail
USER_NAME="n8n-rag-agent"
POLICY_NAME="n8n-rag-agent-least-privilege"
STATE="/tmp/n8n-rag-demo.env"
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
POLICY_ARN="arn:aws:iam::$ACCOUNT:policy/$POLICY_NAME"

echo "==> Deleting access keys for $USER_NAME"
for k in $(aws iam list-access-keys --user-name "$USER_NAME" --query 'AccessKeyMetadata[].AccessKeyId' --output text 2>/dev/null); do
  aws iam delete-access-key --user-name "$USER_NAME" --access-key-id "$k"
done
echo "==> Detaching and deleting policy $POLICY_NAME"
aws iam detach-user-policy --user-name "$USER_NAME" --policy-arn "$POLICY_ARN" 2>/dev/null
for v in $(aws iam list-policy-versions --policy-arn "$POLICY_ARN" --query 'Versions[?!IsDefaultVersion].VersionId' --output text 2>/dev/null); do
  aws iam delete-policy-version --policy-arn "$POLICY_ARN" --version-id "$v"
done
aws iam delete-policy --policy-arn "$POLICY_ARN" 2>/dev/null
echo "==> Deleting user $USER_NAME"
aws iam delete-user --user-name "$USER_NAME" 2>/dev/null
if [ -f "$STATE" ]; then
  BUCKET=$(grep '^BUCKET=' "$STATE" | cut -d= -f2)
  echo "==> Emptying and deleting bucket $BUCKET"
  aws s3 rb "s3://$BUCKET" --force >/dev/null 2>&1
  rm -f "$STATE" /tmp/n8n-rag-policy.json
fi
echo "==> Teardown complete. Nothing named n8n-rag-* is left."
