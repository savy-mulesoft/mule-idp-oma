#!/bin/bash

# Live log monitoring script for Mule IDP Insurance Application

echo "=============================================="
echo "MULE IDP INSURANCE APPLICATION LOG MONITOR"
echo "=============================================="
echo ""
echo "Monitoring location: Anypoint Code Builder Console"
echo ""
echo "📧 EMAIL REQUIREMENTS:"
echo "   To: demo.service.mule@gmail.com"
echo "   Subject: Must contain 'insurance' OR 'application' OR 'OMA'"
echo "   Attachment: PDF file"
echo ""
echo "⚠️  IMPORTANT: Make sure Mule app is running in Anypoint Code Builder!"
echo ""
echo "Looking for log files..."
echo ""

# Find most recent Mule DX platform log
LATEST_LOG=$(find "/Users/sarvarth.bhatnagar/Library/Application Support/Cursor/logs/" -name "mule-dx-platform.log" -type f 2>/dev/null | sort | tail -1)

if [ -n "$LATEST_LOG" ]; then
    echo "✅ Found log file: $LATEST_LOG"
    echo ""
    echo "📊 Recent log entries:"
    echo "=============================================="
    tail -30 "$LATEST_LOG"
    echo ""
    echo "=============================================="
    echo ""
    echo "🔄 Watching for new log entries (Ctrl+C to stop)..."
    echo ""
    tail -f "$LATEST_LOG" 2>/dev/null &
    TAIL_PID=$!
    
    # Wait a bit then check Gmail polling
    sleep 5
    
    echo ""
    echo "=============================================="
    echo "📬 Looking for Gmail polling activity..."
    grep -i "gmail\|email\|attachment" "$LATEST_LOG" 2>/dev/null | tail -10 || echo "No Gmail activity detected yet"
    echo "=============================================="
    
    # Keep tail running
    wait $TAIL_PID
else
    echo "❌ No Mule log file found!"
    echo ""
    echo "Please ensure:"
    echo "1. Anypoint Code Builder is open"
    echo "2. mule-idp-oma project is loaded"
    echo "3. Application is running (Debug/Run)"
    echo ""
    echo "Alternative: Check console output in Anypoint Code Builder"
fi

