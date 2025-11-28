#!/bin/bash

# Test script for /uploadBase64 endpoint using base64.txt file

BASE64_FILE="/Users/sarvarth.bhatnagar/Downloads/base64.txt"
ENDPOINT="https://idp-oma-app-ah8y5d.5sc6y6-3.usa-e2.cloudhub.io/uploadBase64"

echo "🔍 Reading base64 content from $BASE64_FILE..."

# Read the base64 content from file
BASE64_CONTENT=$(cat "$BASE64_FILE")

echo "📤 Sending JSON to $ENDPOINT..."
echo ""

# Create JSON payload with the base64 content
curl -X POST "$ENDPOINT" \
  -H "Content-Type: application/json" \
  -d "{
    \"fileContent\": \"$BASE64_CONTENT\",
    \"filename\": \"insurance-application.pdf\"
  }"

echo ""
echo ""
echo "✅ Request completed!"

