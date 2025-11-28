#!/bin/bash

# Mule Local Startup Script
# Run this after: mvn clean package

echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║     🚀 Starting Mule Application Locally                      ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

# Configuration
MULE_HOME="/Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9"
APP_NAME="mule-idp-oma"
APP_VERSION="1.0.0-SNAPSHOT"
APP_JAR="target/${APP_NAME}-${APP_VERSION}-mule-application.jar"
APPS_DIR="${MULE_HOME}/apps"

# Step 1: Stop any existing Mule app on port 8081
echo "🛑 Stopping any existing Mule app on port 8081..."
PID=$(lsof -ti :8081)
if [ ! -z "$PID" ]; then
  kill -9 $PID 2>/dev/null
  echo "   ✅ Stopped process $PID"
  sleep 2
else
  echo "   ℹ️  No process running on port 8081"
fi

# Step 2: Check if JAR exists
if [ ! -f "$APP_JAR" ]; then
  echo "❌ ERROR: Application JAR not found at $APP_JAR"
  echo "   Please run: mvn clean package"
  exit 1
fi

echo "✅ Found application JAR: $APP_JAR"

# Step 3: Copy JAR to Mule apps directory
echo "📦 Deploying application to Mule runtime..."
cp "$APP_JAR" "$APPS_DIR/"
echo "   ✅ Copied to $APPS_DIR"

# Step 4: Wait for deployment
echo "⏳ Waiting for application to deploy (30 seconds)..."
sleep 30

# Step 5: Check if app started
APP_PID=$(lsof -ti :8081)
if [ ! -z "$APP_PID" ]; then
  echo ""
  echo "╔═══════════════════════════════════════════════════════════════╗"
  echo "║     ✅ APPLICATION STARTED SUCCESSFULLY!                      ║"
  echo "╚═══════════════════════════════════════════════════════════════╝"
  echo ""
  echo "Runtime: Mule 4.8.9 (PID: $APP_PID)"
  echo "Port: 8081"
  echo "Health: http://localhost:8081/health"
  echo "OAuth: http://localhost:8081/authorize"
  echo ""
  echo "📧 PRODUCTION FLOW: Email → IDP → Salesforce"
  echo "   1. Gmail monitors: demo.service.mule@gmail.com"
  echo "   2. IDP extracts referral data"
  echo "   3. Salesforce creates: Account + Contact + Case"
  echo ""
  echo "🧪 TEST SALESFORCE (No email needed):"
  echo "   curl http://localhost:8081/test-salesforce"
  echo "   Uses sample IDP data from sample-idp-response.json"
  echo ""
  echo "🏥 Salesforce: https://trailsignup-328d845a7c03a3.lightning.force.com"
  echo ""
  echo "📺 Monitoring logs (Ctrl+C to stop)..."
  echo "═══════════════════════════════════════════════════════════════"
  echo ""
  
  # Monitor logs
  tail -f "${MULE_HOME}/logs/mule_ee.log" | grep --line-buffered -E "📧|📄|🚀|✅|⏳|📊|🏁|🏥|🎉|🧪|🔗|ERROR|Started app"
else
  echo ""
  echo "❌ ERROR: Application failed to start"
  echo "Check logs: ${MULE_HOME}/logs/mule_ee.log"
  exit 1
fi
