#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# test.sh – testet den FaceRecognition-Service
#   1. Foto in den In-Bucket hochladen
#   2. Warten, bis die JSON-Analyse im Out-Bucket liegt
#   3. JSON nach test/results/ herunterladen
#   4. Erkannte Personen mit MatchConfidence und Dauer ausgeben
#
# Aufruf: ./scripts/test.sh [pfad/zum/foto.jpg]
#         (ohne Parameter wird das erste Bild aus test/images/ verwendet)
#
# Autoren: Deniz Kurt, Rostyslav Kulynych
# Datum:   18.12.2026 (Zeitmessung ergänzt durch Rostyslav Kulynych)
# Quellen: https://docs.aws.amazon.com/cli/latest/reference/s3api/wait/object-exists.html
#          https://jqlang.github.io/jq/manual/
# -----------------------------------------------------------------------------
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_tools aws jq
load_config

# --- Testbild bestimmen -------------------------------------------------------
IMAGE="${1:-}"
if [[ -z "$IMAGE" ]]; then
  IMAGE="$(find "$ROOT_DIR/test/images" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) | sort | head -n 1)"
  [[ -n "$IMAGE" ]] || fail "Kein Testbild in test/images/ gefunden."
fi
[[ -f "$IMAGE" ]] || fail "Datei nicht gefunden: $IMAGE"

FILE_NAME="$(basename "$IMAGE")"
RESULT_KEY="${FILE_NAME%.*}.json"
RESULT_DIR="$ROOT_DIR/test/results"
RESULT_FILE="$RESULT_DIR/$RESULT_KEY"
mkdir -p "$RESULT_DIR"

info "Testzeitpunkt: $(date '+%d.%m.%Y %H:%M:%S')"
info "Testbild:      $FILE_NAME"
print_components

# Altes Resultat entfernen, damit bei mehrfacher Ausführung nicht das alte JSON gelesen wird.
aws s3 rm "s3://$OUT_BUCKET/$RESULT_KEY" >/dev/null 2>&1 || true

# --- 1. Upload ----------------------------------------------------------------
START_TIME="$(date +%s)"   # Startzeit für die Zeitmessung (Sekunden seit 1970)
aws s3 cp "$IMAGE" "s3://$IN_BUCKET/$FILE_NAME" --only-show-errors
ok "Hochgeladen nach s3://$IN_BUCKET/$FILE_NAME"

# --- 2. Warten auf Resultat ---------------------------------------------------
info "Warte auf Analyse-Resultat (max. ca. 100 Sekunden) ..."
if ! aws s3api wait object-exists --bucket "$OUT_BUCKET" --key "$RESULT_KEY"; then
  warn "Kein Resultat erhalten. Letzte Lambda-Logs:"
  aws logs tail "/aws/lambda/$LAMBDA_NAME" --since 5m 2>/dev/null || true
  fail "Test fehlgeschlagen."
fi
END_TIME="$(date +%s)"     # Endzeit: Resultat liegt im Out-Bucket
DURATION=$((END_TIME - START_TIME))

# --- 3. Download --------------------------------------------------------------
aws s3 cp "s3://$OUT_BUCKET/$RESULT_KEY" "$RESULT_FILE" --only-show-errors
ok "Resultat heruntergeladen: test/results/$RESULT_KEY"

# --- 4. Ausgabe ---------------------------------------------------------------
COUNT="$(jq '.CelebrityFaces | length' "$RESULT_FILE")"
UNKNOWN="$(jq '.UnrecognizedFaces | length' "$RESULT_FILE")"

echo
echo "==================== Erkannte Persönlichkeiten ===================="
if [[ "$COUNT" -eq 0 ]]; then
  echo "  Keine bekannte Persönlichkeit erkannt."
else
  printf '  %-35s %s\n' "Name" "MatchConfidence"
  printf '  %-35s %s\n' "-----------------------------------" "---------------"
  jq -r '.CelebrityFaces[] | [.Name, (.MatchConfidence | tostring)] | @tsv' \
    "$RESULT_FILE" | while IFS=$'\t' read -r name conf; do
      LC_NUMERIC=C printf '  %-35s %6.2f %%\n' "$name" "$conf"
    done
fi
echo "-------------------------------------------------------------------"
echo "  Erkannt: $COUNT   |   Nicht erkannte Gesichter: $UNKNOWN"
echo "  Dauer vom Upload bis zum Resultat: $DURATION Sekunden"
echo "==================================================================="
