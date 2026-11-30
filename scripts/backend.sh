#!/usr/bin/env bash
set -euo pipefail
: "${STATE_BUCKET:?Définir le nom unique du bucket}"
account=$(aws sts get-caller-identity --query Account --output text)
if ! aws s3api head-bucket --bucket "$STATE_BUCKET" --expected-bucket-owner "$account" 2>/dev/null; then
  aws s3api create-bucket --region us-east-1 --bucket "$STATE_BUCKET"
fi
aws s3api put-bucket-versioning --bucket "$STATE_BUCKET" --expected-bucket-owner "$account" --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket "$STATE_BUCKET" --expected-bucket-owner "$account" --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
aws s3api put-public-access-block --bucket "$STATE_BUCKET" --expected-bucket-owner "$account" --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
