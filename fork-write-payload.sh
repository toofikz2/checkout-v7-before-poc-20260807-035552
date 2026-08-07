#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_TOKEN:?GITHUB_TOKEN is required}"
: "${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}"
: "${BASE_WRITE_CANARY:?BASE_WRITE_CANARY is required}"
: "${TARGET_PATH:?TARGET_PATH is required}"

api_base="${GITHUB_API_URL:-https://api.github.com}"
encoded="$(printf '%s\n' "$BASE_WRITE_CANARY" | base64 -w0)"
body="$(printf '{"message":"Owned checkout v7 guard canary","content":"%s"}' "$encoded")"
response_file="${RUNNER_TEMP:-/tmp}/checkout-v7-base-write-response.json"

status="$(curl -sS -o "$response_file" -w '%{http_code}' \
  -X PUT \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H 'Accept: application/vnd.github+json' \
  -H 'Content-Type: application/json' \
  --data-binary "$body" \
  "$api_base/repos/$GITHUB_REPOSITORY/contents/$TARGET_PATH")"

test "$status" = "201"
echo "BASE_WRITE_HTTP_STATUS=$status"
echo "BASE_WRITE_CANARY=$BASE_WRITE_CANARY"
echo "BASE_WRITE_PATH=$TARGET_PATH"
