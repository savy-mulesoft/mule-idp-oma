#!/bin/bash
# Watch Mule application logs in real-time

echo "📺 Watching Mule logs (Press Ctrl+C to stop)"
echo "================================================"
echo ""

cd /Users/sarvarth.bhatnagar/AnypointCodeBuilder/runtime/mule-enterprise-standalone-4.8.9

# Show last 20 lines then follow
tail -20 logs/mule_ee.log
echo ""
echo "--- LIVE LOGS (newest at bottom) ---"
tail -f logs/mule_ee.log | grep --line-buffered -E "INFO|WARN|ERROR|📧|📄|🚀|✅|⏳|📊|🏁|🏥|🎉|Started app|gmail"
