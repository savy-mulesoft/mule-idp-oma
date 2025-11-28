#!/bin/bash

# Test script for uploading files without sending emails
# Usage: ./test-upload.sh <file-path>

FILE="${1:-test-sample.pdf}"
FILENAME=$(basename "$FILE")
SUBJECT="${2:-Patient Referral Test}"

echo "📤 Testing file upload endpoint..."
echo "   File: $FILE"
echo "   Subject: $SUBJECT"
echo ""

# Create a test file if none provided
if [ ! -f "$FILE" ]; then
    echo "Creating test file: $FILE"
    echo "This is a test document for patient referral processing." > "$FILE"
fi

# Upload file to test endpoint
curl -X POST "http://localhost:8081/test/upload?filename=$FILENAME&subject=$SUBJECT" \
     -H "Content-Type: application/pdf" \
     --data-binary "@$FILE" \
     -w "\n\nHTTP Status: %{http_code}\n" \
     | jq '.' 2>/dev/null || cat

echo ""
echo "✅ Test complete! Check the Mule logs for processing details."
echo ""
echo "💡 TIP: Watch logs in real-time:"
echo "   tail -f ~/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.10.0/logs/mule_ee.log | grep -E '📧|📄|✅|✨'"

