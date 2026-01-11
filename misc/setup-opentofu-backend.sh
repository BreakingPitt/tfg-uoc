#!/usr/bin/env bash
set -euo pipefail

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Default values
REGION="eu-west-1"
BUCKET_NAME="opentofu-backend-bucket"
DYNAMO_TABLE="opentofu-locks"
PROFILE="default"

DRY_RUN=false
FORCE=false
DELETE=false
DELETE_TABLE=false
RECREATE=false

# Hardening options
KMS_ALIAS="alias/opentofu-backend"
ENABLE_OBJECT_LOCK=false
ENABLE_DDB_SSE_KMS=false

# Tags (S3 necesita JSON; DynamoDB usa Key=.. Value=..)
TAGS_S3_JSON='{"TagSet":[{"Key":"ManagedBy","Value":"OpenTofu"},{"Key":"Project","Value":"HIPAA Compliant Infra"},{"Key":"Compliance","Value":"HIPAA"},{"Key":"Environment","Value":"Production"}]}'
TAGS_DDB_KV=(Key=ManagedBy,Value=OpenTofu Key=Project,Value="HIPAA Compliant Infra" Key=Compliance,Value=HIPAA Key=Environment,Value=Production)

usage() {
  echo "Usage: $0 [--bucket NAME] [--table NAME] [--region REGION] [--profile AWS_PROFILE] [--dry-run] [--recreate] [--delete] [--delete-table]"
  echo "       [--kms-alias alias/NAME] [--object-lock] [--ddb-sse-kms]"
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --bucket) BUCKET_NAME="$2"; shift 2 ;;
    --table) DYNAMO_TABLE="$2"; shift 2 ;;
    --region) REGION="$2"; shift 2 ;;
    --profile) PROFILE="$2"; shift 2 ;;
    --kms-alias) KMS_ALIAS="$2"; shift 2 ;;
    --object-lock) ENABLE_OBJECT_LOCK=true; shift ;;
    --ddb-sse-kms) ENABLE_DDB_SSE_KMS=true; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    --force) FORCE=true; shift ;;
    --delete) DELETE=true; shift ;;
    --delete-table) DELETE_TABLE=true; shift ;;
    --recreate) RECREATE=true; shift ;;
    -h|--help) usage ;;
    *) echo -e "${RED}Unknown option: $1${NC}"; usage ;;
  esac
done

run_cmd() {
  local MSG="$1"; shift
  echo -e "${BLUE}${MSG}...${NC}"

  if [[ "$DRY_RUN" == true ]]; then
    echo -e "${YELLOW}DRY RUN: $*${NC}"
    return 0
  fi

  if "$@"; then
    echo -e "${GREEN}✔ $MSG${NC}"
  else
    echo -e "${RED}✖ $MSG${NC}"
    exit 1
  fi
}

echo -e "${BLUE}Backend management script starting...${NC}"
echo -e "Bucket:        ${BUCKET_NAME}"
echo -e "Table:         ${DYNAMO_TABLE}"
echo -e "Region:        ${REGION}"
echo -e "Profile:       ${PROFILE}"
echo -e "Dry run:       ${DRY_RUN}"
echo -e "Force:         ${FORCE}"
echo -e "Delete:        ${DELETE}"
echo -e "Delete table:  ${DELETE_TABLE}"
echo -e "Recreate:      ${RECREATE}"
echo -e "KMS alias:     ${KMS_ALIAS}"
echo -e "Object Lock:   ${ENABLE_OBJECT_LOCK}"
echo -e "DDB SSE-KMS:   ${ENABLE_DDB_SSE_KMS}"

# -----------------------------
# Delete-only operations
# -----------------------------
if [[ "$DELETE_TABLE" == true ]]; then
  run_cmd "Deleting DynamoDB table ${DYNAMO_TABLE}" \
    aws dynamodb delete-table \
      --table-name "${DYNAMO_TABLE}" \
      --region "${REGION}" \
      --profile "${PROFILE}"

  run_cmd "Waiting for table deletion" \
    aws dynamodb wait table-not-exists \
      --table-name "${DYNAMO_TABLE}" \
      --region "${REGION}" \
      --profile "${PROFILE}"

  echo -e "${GREEN}✔ Table deleted${NC}"
  exit 0
fi

if [[ "$DELETE" == true ]]; then
  run_cmd "Emptying bucket ${BUCKET_NAME}" \
    aws s3 rm "s3://${BUCKET_NAME}" --recursive --profile "${PROFILE}"

  run_cmd "Deleting bucket ${BUCKET_NAME}" \
    aws s3api delete-bucket \
      --bucket "${BUCKET_NAME}" \
      --region "${REGION}" \
      --profile "${PROFILE}"

  run_cmd "Deleting table ${DYNAMO_TABLE}" \
    aws dynamodb delete-table \
      --table-name "${DYNAMO_TABLE}" \
      --region "${REGION}" \
      --profile "${PROFILE}"

  run_cmd "Waiting for table deletion" \
    aws dynamodb wait table-not-exists \
      --table-name "${DYNAMO_TABLE}" \
      --region "${REGION}" \
      --profile "${PROFILE}"

  echo -e "${GREEN}✔ Backend deleted${NC}"
  exit 0
fi

# -----------------------------
# Ensure KMS CMK exists (alias)
# -----------------------------
KMS_KEY_ARN=""
KMS_KEY_ID=""

if aws kms describe-key --key-id "${KMS_ALIAS}" --region "${REGION}" --profile "${PROFILE}" >/dev/null 2>&1; then
  echo -e "${YELLOW}KMS alias exists: ${KMS_ALIAS}${NC}"
  if [[ "$DRY_RUN" == false ]]; then
    KMS_KEY_ARN="$(aws kms describe-key --key-id "${KMS_ALIAS}" --region "${REGION}" --profile "${PROFILE}" --query 'KeyMetadata.Arn' --output text)"
    KMS_KEY_ID="$(aws kms describe-key --key-id "${KMS_ALIAS}" --region "${REGION}" --profile "${PROFILE}" --query 'KeyMetadata.KeyId' --output text)"
  fi
else
  # Create key
  if [[ "$DRY_RUN" == true ]]; then
    echo -e "${YELLOW}DRY RUN: would create KMS key and alias ${KMS_ALIAS}${NC}"
  else
    echo -e "${BLUE}Creating KMS key for backend state...${NC}"
    KMS_KEY_ARN="$(aws kms create-key \
      --description "KMS key for OpenTofu/Terraform remote state (HIPAA)" \
      --key-usage ENCRYPT_DECRYPT \
      --origin AWS_KMS \
      --region "${REGION}" \
      --profile "${PROFILE}" \
      --query 'KeyMetadata.Arn' \
      --output text)"
    KMS_KEY_ID="$(aws kms describe-key --key-id "${KMS_KEY_ARN}" --region "${REGION}" --profile "${PROFILE}" --query 'KeyMetadata.KeyId' --output text)"

    echo -e "${GREEN}✔ Created KMS key: ${KMS_KEY_ARN}${NC}"

    run_cmd "Creating KMS alias ${KMS_ALIAS}" \
      aws kms create-alias \
        --alias-name "${KMS_ALIAS}" \
        --target-key-id "${KMS_KEY_ID}" \
        --region "${REGION}" \
        --profile "${PROFILE}"

    run_cmd "Enabling KMS key rotation" \
      aws kms enable-key-rotation \
        --key-id "${KMS_KEY_ID}" \
        --region "${REGION}" \
        --profile "${PROFILE}"
  fi
fi

# -----------------------------
# Bucket create/recreate
# -----------------------------
BUCKET_EXISTS=false
if aws s3api head-bucket --bucket "${BUCKET_NAME}" --profile "${PROFILE}" 2>/dev/null; then
  BUCKET_EXISTS=true
fi

if [[ "$RECREATE" == true ]]; then
  echo -e "${YELLOW}Recreating bucket ${BUCKET_NAME}${NC}"
  run_cmd "Emptying bucket" \
    aws s3 rm "s3://${BUCKET_NAME}" --recursive --profile "${PROFILE}"

  run_cmd "Deleting bucket" \
    aws s3api delete-bucket \
      --bucket "${BUCKET_NAME}" \
      --region "${REGION}" \
      --profile "${PROFILE}"

  BUCKET_EXISTS=false
fi

if [[ "$BUCKET_EXISTS" == false ]]; then
  if [[ "$ENABLE_OBJECT_LOCK" == true ]]; then
    run_cmd "Creating bucket ${BUCKET_NAME} (Object Lock enabled)" \
      aws s3api create-bucket \
        --bucket "${BUCKET_NAME}" \
        --region "${REGION}" \
        --create-bucket-configuration LocationConstraint="${REGION}" \
        --object-lock-enabled-for-bucket \
        --profile "${PROFILE}"
  else
    run_cmd "Creating bucket ${BUCKET_NAME}" \
      aws s3api create-bucket \
        --bucket "${BUCKET_NAME}" \
        --region "${REGION}" \
        --create-bucket-configuration LocationConstraint="${REGION}" \
        --profile "${PROFILE}"
  fi
else
  echo -e "${YELLOW}Bucket exists, skipping creation${NC}"
  if [[ "$ENABLE_OBJECT_LOCK" == true ]]; then
    echo -e "${YELLOW}NOTE: Object Lock no se puede activar después de crear el bucket. Si lo necesitas, usa --recreate con --object-lock.${NC}"
  fi
fi

# -----------------------------
# S3 Hardening: BPA, versioning, SSE-KMS, TLS-only, tags
# -----------------------------
run_cmd "Enabling S3 Block Public Access on ${BUCKET_NAME}" \
  aws s3api put-public-access-block \
    --bucket "${BUCKET_NAME}" \
    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true \
    --region "${REGION}" \
    --profile "${PROFILE}"

run_cmd "Enabling S3 Versioning on ${BUCKET_NAME}" \
  aws s3api put-bucket-versioning \
    --bucket "${BUCKET_NAME}" \
    --versioning-configuration Status=Enabled \
    --region "${REGION}" \
    --profile "${PROFILE}"

# Default encryption SSE-KMS (BucketKeyEnabled reduce coste de KMS en algunos casos)
if [[ "$DRY_RUN" == false && -z "${KMS_KEY_ARN}" ]]; then
  # fallback si venimos de alias existente pero DRY_RUN false: debería estar, pero por seguridad
  KMS_KEY_ARN="$(aws kms describe-key --key-id "${KMS_ALIAS}" --region "${REGION}" --profile "${PROFILE}" --query 'KeyMetadata.Arn' --output text)"
fi

run_cmd "Enabling SSE-KMS default encryption on ${BUCKET_NAME}" \
  aws s3api put-bucket-encryption \
    --bucket "${BUCKET_NAME}" \
    --server-side-encryption-configuration "Rules=[{ApplyServerSideEncryptionByDefault={SSEAlgorithm=aws:kms,KMSMasterKeyID=${KMS_KEY_ARN}},BucketKeyEnabled=true}]" \
    --region "${REGION}" \
    --profile "${PROFILE}"

# TLS-only policy (aws:SecureTransport)
TLS_POLICY=$(cat <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyInsecureTransport",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": [
        "arn:aws:s3:::${BUCKET_NAME}",
        "arn:aws:s3:::${BUCKET_NAME}/*"
      ],
      "Condition": {
        "Bool": { "aws:SecureTransport": "false" }
      }
    }
  ]
}
EOF
)

run_cmd "Applying TLS-only bucket policy on ${BUCKET_NAME}" \
  aws s3api put-bucket-policy \
    --bucket "${BUCKET_NAME}" \
    --policy "${TLS_POLICY}" \
    --region "${REGION}" \
    --profile "${PROFILE}"

run_cmd "Tagging bucket ${BUCKET_NAME}" \
  aws s3api put-bucket-tagging \
    --bucket "${BUCKET_NAME}" \
    --tagging "${TAGS_S3_JSON}" \
    --region "${REGION}" \
    --profile "${PROFILE}"

# -----------------------------
# DynamoDB create/recreate
# -----------------------------
TABLE_EXISTS=false
if aws dynamodb describe-table --table-name "${DYNAMO_TABLE}" --region "${REGION}" --profile "${PROFILE}" >/dev/null 2>&1; then
  TABLE_EXISTS=true
fi

if [[ "$RECREATE" == true ]]; then
  echo -e "${YELLOW}Recreating table ${DYNAMO_TABLE}${NC}"

  run_cmd "Deleting table" \
    aws dynamodb delete-table \
      --table-name "${DYNAMO_TABLE}" \
      --region "${REGION}" \
      --profile "${PROFILE}"

  run_cmd "Waiting for table deletion" \
    aws dynamodb wait table-not-exists \
      --table-name "${DYNAMO_TABLE}" \
      --region "${REGION}" \
      --profile "${PROFILE}"

  TABLE_EXISTS=false
fi

if [[ "$TABLE_EXISTS" == false ]]; then
  run_cmd "Creating table ${DYNAMO_TABLE}" \
    aws dynamodb create-table \
      --table-name "${DYNAMO_TABLE}" \
      --attribute-definitions AttributeName=LockID,AttributeType=S \
      --key-schema AttributeName=LockID,KeyType=HASH \
      --billing-mode PAY_PER_REQUEST \
      --region "${REGION}" \
      --profile "${PROFILE}"

  run_cmd "Waiting for table creation" \
    aws dynamodb wait table-exists \
      --table-name "${DYNAMO_TABLE}" \
      --region "${REGION}" \
      --profile "${PROFILE}"
else
  echo -e "${YELLOW}Table exists, skipping creation${NC}"
fi

# Tag DynamoDB table
if [[ "$DRY_RUN" == false ]]; then
  TABLE_ARN="$(aws dynamodb describe-table --table-name "${DYNAMO_TABLE}" --region "${REGION}" --profile "${PROFILE}" --query 'Table.TableArn' --output text)"
else
  TABLE_ARN="arn:aws:dynamodb:${REGION}:ACCOUNT:table/${DYNAMO_TABLE}"
fi

run_cmd "Tagging DynamoDB table ${DYNAMO_TABLE}" \
  aws dynamodb tag-resource \
    --resource-arn "${TABLE_ARN}" \
    --tags "${TAGS_DDB_KV[@]}" \
    --region "${REGION}" \
    --profile "${PROFILE}"

# Optional: Force SSE-KMS on DynamoDB (DDB ya cifra por defecto, esto solo fuerza CMK)
if [[ "$ENABLE_DDB_SSE_KMS" == true ]]; then
  run_cmd "Enabling DynamoDB SSE-KMS (CMK) on ${DYNAMO_TABLE}" \
    aws dynamodb update-table \
      --table-name "${DYNAMO_TABLE}" \
      --sse-specification Enabled=true,SSEType=KMS,KMSMasterKeyId="${KMS_KEY_ARN}" \
      --region "${REGION}" \
      --profile "${PROFILE}"
fi

echo -e "${GREEN}✔ Backend setup completed (hardened)${NC}"
echo -e "Bucket: ${BUCKET_NAME}"
echo -e "Table:  ${DYNAMO_TABLE}"
echo -e "KMS:    ${KMS_ALIAS}"

