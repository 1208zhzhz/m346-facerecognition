#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# common.sh – gemeinsame Funktionen für init.sh, test.sh und cleanup.sh
# Autor:   Deniz Kurt (mit KI-Unterstützung erstellt, siehe docs/ki-nutzung.md)
# Datum:   03.12.2026, überarbeitet 17.12.2026
# Quellen: https://docs.aws.amazon.com/cli/latest/reference/sts/get-caller-identity.html
#          https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucketnamingrules.html
#          https://www.gnu.org/software/bash/manual/bash.html
# -----------------------------------------------------------------------------

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

# Farbige Ausgabe für bessere Lesbarkeit
info()  { printf '\033[1;34m[INFO]\033[0m  %s\n' "$*"; }
ok()    { printf '\033[1;32m[OK]\033[0m    %s\n' "$*"; }
warn()  { printf '\033[1;33m[WARN]\033[0m  %s\n' "$*"; }
fail()  { printf '\033[1;31m[FEHLER]\033[0m %s\n' "$*" >&2; exit 1; }

# Prüft, ob alle benötigten Programme installiert sind.
require_tools() {
  for tool in "$@"; do
    command -v "$tool" >/dev/null 2>&1 || fail "'$tool' ist nicht installiert (siehe README, Voraussetzungen)."
  done
}

# Lädt die Konfiguration und leitet die Komponenten-Namen ab.
load_config() {
  # shellcheck source=../config/config.env
  source "$ROOT_DIR/config/config.env"
  export AWS_DEFAULT_REGION="$AWS_REGION"

  ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text 2>/dev/null)" \
    || fail "Keine gültigen AWS-Credentials. Learner-Lab starten und ~/.aws/credentials aktualisieren."

  IN_BUCKET="${IN_BUCKET:-${PROJECT_PREFIX}-in-${ACCOUNT_ID}}"
  OUT_BUCKET="${OUT_BUCKET:-${PROJECT_PREFIX}-out-${ACCOUNT_ID}}"
  LAMBDA_ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/${LAMBDA_ROLE_NAME}"
}

print_components() {
  echo
  echo "  Region:          $AWS_REGION"
  echo "  In-Bucket:       $IN_BUCKET"
  echo "  Out-Bucket:      $OUT_BUCKET"
  echo "  Lambda-Funktion: $LAMBDA_NAME"
  echo "  Lambda-Rolle:    $LAMBDA_ROLE_ARN"
  echo
}
