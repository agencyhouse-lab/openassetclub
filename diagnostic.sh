#!/bin/bash
echo "🔍 OpenAssetClub Diagnostic"
echo "==========================="

# Check directories
echo ""
echo "1. Project Directory:"
ls -la /root/openassetclub/ 2>/dev/null || echo "❌ Directory not found"

# Check Python
echo ""
echo "2. Python Environment:"
if [ -f "/root/openassetclub/venv/bin/python" ]; then
    echo "✅ Virtual environment exists"
    source /root/openassetclub/venv/bin/activate
    python --version
else
    echo "❌ Virtual environment NOT found"
fi

# Check files
echo ""
echo "3. Required Files:"
for file in main.py database.py requirements.txt .env; do
    if [ -f "/root/openassetclub/$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file missing"
    fi
done

# Check service
echo ""
echo "4. Service Status:"
systemctl status openassetclub-api 2>&1 | grep -E "Active|inactive" || echo "Service not configured"

# Check port
echo ""
echo "5. Port 8000:"
netstat -tuln 2>/dev/null | grep 8000 || echo "Port not listening"

# Test endpoint
echo ""
echo "6. API Test:"
curl -s http://localhost:8000/health 2>/dev/null | head -c 100 || echo "API not responding"

echo ""
echo "=== Diagnostic Complete ==="
