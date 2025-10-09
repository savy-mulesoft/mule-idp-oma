#!/bin/bash

# IDP Extraction Test Script for Insurance Application
# This script will authenticate with IDP and submit the insurance PDF for extraction

set -e

# Configuration from config.yaml
CLIENT_ID="2ae9ee9b988a43ca8c4bf550c12e5876"
CLIENT_SECRET="Df84617c29E846509d2c3a714669eD38"
ORG_ID="e5c02810-ef86-427e-8e6b-f3d3abe55974"
ACTION_ID="e43e07b6-54d2-4be6-9114-59f0d3aa8e99"
ACTION_VERSION="1.1.0"

PDF_FILE="/Users/sarvarth.bhatnagar/mule-idp-oma/src/main/resources/idp-resources/OMA_Insurance_Application_Final_v7.pdf"

echo "=========================================="
echo "IDP INSURANCE APPLICATION EXTRACTION TEST"
echo "=========================================="
echo ""
echo "Action ID: $ACTION_ID"
echo "Org ID: $ORG_ID"
echo "PDF: $(basename "$PDF_FILE")"
echo ""

# Step 1: Get OAuth Access Token
echo "Step 1: Getting OAuth Access Token..."
echo ""

TOKEN_RESPONSE=$(curl -s -X POST "https://anypoint.mulesoft.com/accounts/api/v2/oauth2/token" \
  -H "Content-Type: application/json" \
  -d "{
    \"client_id\": \"$CLIENT_ID\",
    \"client_secret\": \"$CLIENT_SECRET\",
    \"grant_type\": \"client_credentials\"
  }")

ACCESS_TOKEN=$(echo "$TOKEN_RESPONSE" | python3 -c "import sys, json; print(json.load(sys.stdin).get('access_token', ''))")

if [ -z "$ACCESS_TOKEN" ]; then
  echo "❌ Failed to get access token!"
  echo "Response: $TOKEN_RESPONSE"
  exit 1
fi

echo "✅ Access Token received: ${ACCESS_TOKEN:0:20}..."
echo ""

# Step 2: Submit PDF for Extraction
echo "Step 2: Submitting PDF to IDP for extraction..."
echo ""

EXTRACTION_RESPONSE=$(curl -s -X POST "https://idp-rt.us-east-1.anypoint.mulesoft.com/api/v1/organizations/$ORG_ID/actions/$ACTION_ID/versions/$ACTION_VERSION/executions" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: multipart/form-data" \
  -F "document=@$PDF_FILE")

echo "=========================================="
echo "IDP EXTRACTION RESPONSE:"
echo "=========================================="
echo "$EXTRACTION_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$EXTRACTION_RESPONSE"
echo ""

# Save response to file
echo "$EXTRACTION_RESPONSE" > /Users/sarvarth.bhatnagar/mule-idp-oma/idp-extraction-response.json
echo "✅ Response saved to: idp-extraction-response.json"
echo ""

# Step 3: Compare with expected structure
echo "=========================================="
echo "COMPLETE CURL COMMANDS FOR REFERENCE:"
echo "=========================================="
echo ""
echo "# 1. Get OAuth Token:"
echo "curl -X POST 'https://anypoint.mulesoft.com/accounts/api/v2/oauth2/token' \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -d '{"
echo "    \"client_id\": \"$CLIENT_ID\","
echo "    \"client_secret\": \"$CLIENT_SECRET\","
echo "    \"grant_type\": \"client_credentials\""
echo "  }'"
echo ""
echo "# 2. Submit PDF for Extraction:"
echo "curl -X POST 'https://idp-rt.us-east-1.anypoint.mulesoft.com/api/v1/organizations/$ORG_ID/actions/$ACTION_ID/versions/$ACTION_VERSION/executions' \\"
echo "  -H 'Authorization: Bearer YOUR_ACCESS_TOKEN' \\"
echo "  -H 'Content-Type: multipart/form-data' \\"
echo "  -F 'document=@$PDF_FILE'"
echo ""

