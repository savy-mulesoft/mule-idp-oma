#!/bin/bash

echo "🔄 Restarting Mule Application..."
echo ""

# Stop standalone Mule runtime
echo "🛑 Stopping Mule runtime..."
cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9
./bin/mule stop

# Wait for shutdown
sleep 5

# Start Mule runtime
echo "🚀 Starting Mule runtime..."
./bin/mule start

echo "✅ Mule runtime restarted!"
echo "📺 Monitor logs:"
echo "   tail -f logs/mule_ee.log | grep -E 'Started app|ERROR|📧|✅'"
