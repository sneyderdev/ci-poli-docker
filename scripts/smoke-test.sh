#!/usr/bin/env sh
set -eu

URL="${API_URL:-http://localhost:3000}"
TEXT="prueba-$(date +%s)"

for _ in $(seq 1 30); do
  curl -sf "$URL/health" > /dev/null && break
  sleep 1
done

CREATED=$(curl -sf -X POST "$URL/notes" -H 'Content-Type: application/json' -d "{\"text\":\"$TEXT\"}")
echo "$CREATED"
ID=$(echo "$CREATED" | sed -n 's/.*"id":\([0-9]*\).*/\1/p')

curl -sf "$URL/notes" | grep -q "$TEXT"
echo "OK: la nota \"$TEXT\" aparece en el listado"

curl -sf "$URL/notes/$ID" | grep -q "$TEXT"
echo "OK: la nota $ID se leyó por id desde db"
