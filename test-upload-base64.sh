#!/bin/bash

# Test script for /uploadBase64 endpoint
# This simulates how Salesforce Flow would send data

PDF_FILE="/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/resources/idp-resources/OMA_Insurance_Application_Final_v7.pdf"
ENDPOINT="http://localhost:8081/uploadBase64"

echo "🔍 Converting PDF to Base64..."
BASE64_CONTENT=$(base64 -i "$PDF_FILE")

echo "📤 Sending to $ENDPOINT..."
echo ""

curl -X POST "$ENDPOINT" \
  -H "Content-Type: application/json" \
  -d "{
    \"fileContent\": \"$BASE64_CONTENT\",
    \"filename\": \"OMA_Insurance_Application_Final_v7.pdf\"
  }"

echo ""
echo ""
echo "✅ Request completed!"

