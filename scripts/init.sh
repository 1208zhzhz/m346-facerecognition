#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# init.sh – installiert den FaceRecognition-Service vollautomatisch (IaC)
#   1. In-Bucket und Out-Bucket erstellen
#   2. Lambda-Funktion erstellen bzw. aktualisieren
#   3. S3-Trigger (In-Bucket -> Lambda) einrichten
# Das Skript ist idempotent: mehrfache Ausführung ist fehlerfrei möglich.
#
# Autor:   Deniz Kurt (mit KI-Unterstützung erstellt, siehe docs/ki-nutzung.md)
# Datum:   03.12.2026, überarbeitet 17.12.2026
# Quellen: https://docs.aws.amazon.com/cli/latest/reference/s3api/
#          https://docs.aws.amazon.com/cli/latest/reference/lambda/
#          https://docs.aws.amazon.com/lambda/latest/dg/with-s3-example.html
# -----------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_tools aws zip
load_config

info "Folgende Komponenten werden installiert:"
print_components

# --- 1. Buckets ---------------------------------------------------------------
create_bucket() {
  local bucket="$1"
  if aws s3api head-bucket --bucket "$bucket" >/dev/null 2>&1; then
    ok "Bucket existiert bereits: $bucket"
    return
  fi
  if [[ "$AWS_REGION" == "us-east-1" ]]; then
    aws s3api create-bucket --bucket "$bucket" >/dev/null
  else
    aws s3api create-bucket --bucket "$bucket" \
      --create-bucket-configuration LocationConstraint="$AWS_REGION" >/dev/null
  fi
  aws s3api wait bucket-exists --bucket "$bucket"
  ok "Bucket erstellt: $bucket"
}

create_bucket "$IN_BUCKET"
create_bucket "$OUT_BUCKET"

# --- 2. Lambda-Funktion -------------------------------------------------------
BUILD_DIR="$ROOT_DIR/build"
ZIP_FILE="$BUILD_DIR/function.zip"
mkdir -p "$BUILD_DIR"
rm -f "$ZIP_FILE"
zip -j -q "$ZIP_FILE" "$ROOT_DIR/lambda/index.mjs"
info "Lambda-Code gepackt: build/function.zip"

if aws lambda get-function --function-name "$LAMBDA_NAME" >/dev/null 2>&1; then
  info "Lambda-Funktion existiert, wird aktualisiert ..."
  aws lambda update-function-code --function-name "$LAMBDA_NAME" \
    --zip-file "fileb://$ZIP_FILE" >/dev/null
  aws lambda wait function-updated-v2 --function-name "$LAMBDA_NAME"
  aws lambda update-function-configuration --function-name "$LAMBDA_NAME" \
    --runtime "$LAMBDA_RUNTIME" --timeout "$LAMBDA_TIMEOUT" --memory-size "$LAMBDA_MEMORY" \
    --environment "Variables={OUT_BUCKET=$OUT_BUCKET}" >/dev/null
  aws lambda wait function-updated-v2 --function-name "$LAMBDA_NAME"
  ok "Lambda-Funktion aktualisiert: $LAMBDA_NAME"
else
  aws lambda create-function --function-name "$LAMBDA_NAME" \
    --runtime "$LAMBDA_RUNTIME" --handler index.handler \
    --role "$LAMBDA_ROLE_ARN" --zip-file "fileb://$ZIP_FILE" \
    --timeout "$LAMBDA_TIMEOUT" --memory-size "$LAMBDA_MEMORY" \
    --environment "Variables={OUT_BUCKET=$OUT_BUCKET}" >/dev/null
  aws lambda wait function-active-v2 --function-name "$LAMBDA_NAME"
  ok "Lambda-Funktion erstellt: $LAMBDA_NAME"
fi

LAMBDA_ARN="$(aws lambda get-function --function-name "$LAMBDA_NAME" \
  --query 'Configuration.FunctionArn' --output text)"

# --- 3. Trigger: In-Bucket -> Lambda ------------------------------------------
# Berechtigung, damit S3 die Lambda-Funktion aufrufen darf (vorher entfernen -> idempotent).
aws lambda remove-permission --function-name "$LAMBDA_NAME" \
  --statement-id s3-invoke-permission >/dev/null 2>&1 || true
aws lambda add-permission --function-name "$LAMBDA_NAME" \
  --statement-id s3-invoke-permission --action lambda:InvokeFunction \
  --principal s3.amazonaws.com --source-arn "arn:aws:s3:::$IN_BUCKET" \
  --source-account "$ACCOUNT_ID" >/dev/null
ok "Aufruf-Berechtigung für S3 gesetzt"

# Ein Trigger pro Bildformat (Rekognition unterstützt nur JPEG/PNG).
NOTIFICATION_CONFIG=$(cat <<EOF
{
  "LambdaFunctionConfigurations": [
    { "Id": "jpg",  "LambdaFunctionArn": "$LAMBDA_ARN", "Events": ["s3:ObjectCreated:*"],
      "Filter": { "Key": { "FilterRules": [ { "Name": "suffix", "Value": ".jpg" } ] } } },
    { "Id": "jpeg", "LambdaFunctionArn": "$LAMBDA_ARN", "Events": ["s3:ObjectCreated:*"],
      "Filter": { "Key": { "FilterRules": [ { "Name": "suffix", "Value": ".jpeg" } ] } } },
    { "Id": "png",  "LambdaFunctionArn": "$LAMBDA_ARN", "Events": ["s3:ObjectCreated:*"],
      "Filter": { "Key": { "FilterRules": [ { "Name": "suffix", "Value": ".png" } ] } } }
  ]
}
EOF
)
# Die neue Berechtigung ist bei AWS nicht immer sofort aktiv -> bis zu 5 Versuche.
for attempt in 1 2 3 4 5; do
  if aws s3api put-bucket-notification-configuration --bucket "$IN_BUCKET" \
       --notification-configuration "$NOTIFICATION_CONFIG" 2>/dev/null; then
    break
  fi
  [[ "$attempt" -eq 5 ]] && fail "S3-Trigger konnte nicht eingerichtet werden."
  warn "Trigger noch nicht möglich, neuer Versuch in 5 Sekunden ($attempt/5) ..."
  sleep 5
done
ok "S3-Trigger eingerichtet (.jpg, .jpeg, .png)"

echo
ok "Installation abgeschlossen. Verwendete Komponenten:"
print_components
info "Test starten mit: ./scripts/test.sh test/images/<foto>.jpg"
