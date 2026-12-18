#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# cleanup.sh – entfernt alle Komponenten des FaceRecognition-Service
# (Buckets inkl. Inhalt, Lambda-Funktion, CloudWatch-Log-Gruppe)
#
# Aufruf: ./scripts/cleanup.sh       (mit Rückfrage)
#         ./scripts/cleanup.sh -y    (ohne Rückfrage)
#
# Autoren: Deniz Kurt, Rostyslav Kulynych
# Datum:   18.12.2026 (Option -y ergänzt durch Rostyslav Kulynych)
# Quellen: https://docs.aws.amazon.com/cli/latest/reference/s3/rb.html
#          https://docs.aws.amazon.com/cli/latest/reference/lambda/delete-function.html
# -----------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_tools aws
load_config

# Option -y: ohne Rückfrage löschen
AUTO_CONFIRM=false
if [[ "${1:-}" == "-y" ]]; then
  AUTO_CONFIRM=true
fi

info "Folgende Komponenten werden gelöscht:"
print_components

if [[ "$AUTO_CONFIRM" == false ]]; then
  read -r -p "Wirklich löschen? (j/N) " answer
  [[ "$answer" =~ ^[jJyY]$ ]] || { info "Abgebrochen."; exit 0; }
else
  info "Option -y gesetzt, lösche ohne Rückfrage."
fi

for bucket in "$IN_BUCKET" "$OUT_BUCKET"; do
  if aws s3api head-bucket --bucket "$bucket" >/dev/null 2>&1; then
    aws s3 rb "s3://$bucket" --force >/dev/null
    ok "Bucket gelöscht: $bucket"
  else
    warn "Bucket nicht vorhanden: $bucket"
  fi
done

if aws lambda get-function --function-name "$LAMBDA_NAME" >/dev/null 2>&1; then
  aws lambda delete-function --function-name "$LAMBDA_NAME"
  ok "Lambda-Funktion gelöscht: $LAMBDA_NAME"
else
  warn "Lambda-Funktion nicht vorhanden: $LAMBDA_NAME"
fi

aws logs delete-log-group --log-group-name "/aws/lambda/$LAMBDA_NAME" 2>/dev/null \
  && ok "Log-Gruppe gelöscht" || true

ok "Aufräumen abgeschlossen."
