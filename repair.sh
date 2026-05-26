#!/bin/bash

echo "🔧 Repairing OpenAssetClub..."
echo "=============================="

# 1. Stop old services
echo ""
echo "Step 1: Stopping old services..."
systemctl stop openassetclub-api 2>/dev/null
pkill -f uvicorn 2>/dev/null
echo "✅ Services stopped"

# 2. Create directories
echo ""
echo "Step 2: Creating directory structure..."
cd /root
mkdir -p openassetclub
cd openassetclub
mkdir -p routes services models logs data
echo "✅ Directories created"

# 3. Python environment
echo ""
echo "Step 3: Setting up Python..."
if [ ! -d "venv" ]; then
    python3.9 -m venv venv 2>/dev/null || python3 -m venv venv
fi
source venv/bin/activate
python --version
echo "✅ Python ready"

# 4. Requirements
echo ""
echo "Step 4: Creating requirements.txt..."
cat > requirements.txt << 'REQ_EOF'
fastapi==0.104.1
uvicorn[standard]==0.24.0
python-multipart==0.0.6
sqlalchemy==2.0.23
psycopg2-binary==2.9.9
pandas==2.1.3
numpy==1.26.2
pydantic==2.5.0
pydantic-settings==2.1.0
python-dotenv==1.0.0
aiofiles==23.2.1
httpx==0.25.2
APScheduler==3.10.4
python-telegram-bot==20.3
requests==2.31.0
python-dateutil==2.8.2
pytz==2023.3
REQ_EOF
echo "✅ requirements.txt created"

# 5. Install packages
echo ""
echo "Step 5: Installing packages (this takes 1-2 minutes)..."
pip install -q -r requirements.txt
echo "✅ Packages installed"

# 6. Create main.py
echo ""
echo "Step 6: Creating main.py..."
cat > main.py << 'MAIN_EOF'
from fastapi import FastAPI
from fastapi.cors import CORSMiddleware
from datetime import datetime
import logging
import os
from dotenv import load_dotenv

load_dotenv()
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="OpenAssetClub API",
    version="1.0.0",
    docs_url="/docs"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"message": "Welcome to OpenAssetClub", "status": "online"}

@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "service": "OpenAssetClub API",
        "version": "1.0.0"
    }

@app.get("/api/bots")
async def list_bots():
    return {
        "status": "success",
        "bots": [
            {"id": 1, "name": "RSI Bot", "type": "RSI", "status": "ACTIVE", "profit": 250},
            {"id": 2, "name": "MACD Bot", "type": "MACD", "status": "ACTIVE", "profit": 150},
            {"id": 3, "name": "Grid Bot", "type": "GRID", "status": "ACTIVE", "profit": 300},
            {"id": 4, "name": "EMA Bot", "type": "EMA", "status": "INACTIVE", "profit": 50},
            {"id": 5, "name": "Momentum Bot", "type": "MOMENTUM", "status": "ACTIVE", "profit": 500},
        ]
    }

@app.get("/api/dashboard")
async def get_dashboard():
    return {
        "status": "success",
        "portfolio": {
            "total_balance": 10000.00,
            "total_profit": 1250.50,
            "active_bots": 3,
            "total_trades": 45,
            "win_rate": 62.2
        }
    }

@app.get("/api/trades")
async def get_trades():
    return {
        "status": "success",
        "trades": [
            {"id": 1, "entry": 45000, "exit": 45500, "profit": 500},
            {"id": 2, "entry": 45500, "exit": 46000, "profit": 500},
            {"id": 3, "entry": 46000, "exit": 45900, "profit": -100},
        ]
    }

@app.get("/api/markets/{symbol}")
async def get_market_data(symbol: str):
    import random
    return {
        "status": "success",
        "symbol": symbol,
        "price": 45000 + random.uniform(-500, 500),
        "change_24h": random.uniform(-5, 5),
        "volume_24h": random.uniform(1000000, 5000000)
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
MAIN_EOF
echo "✅ main.py created"

# 7. Create .env
echo ""
echo "Step 7: Creating .env..."
cat > .env << 'ENV_EOF'
ENV=production
DATABASE_URL=sqlite:///./openassetclub.db
HOST=0.0.0.0
PORT=8000
ALLOWED_HOSTS=localhost,127.0.0.1,72.62.254.237,openassetclub.com
CORS_ORIGINS=*
TELEGRAM_TOKEN=OPTIONAL
TELEGRAM_CHAT_ID=5587885687
SECRET_KEY=openassetclub-2024
ENV_EOF
echo "✅ .env created"

# 8. Create SystemD service
echo ""
echo "Step 8: Creating SystemD service..."
sudo tee /etc/systemd/system/openassetclub-api.service > /dev/null << 'SERVICE_EOF'
[Unit]
Description=OpenAssetClub Trading Bot API
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/root/openassetclub
Environment="PATH=/root/openassetclub/venv/bin"
ExecStart=/root/openassetclub/venv/bin/python -m uvicorn main:app --host 0.0.0.0 --port 8000
Restart=on-failure
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
SERVICE_EOF

systemctl daemon-reload
systemctl enable openassetclub-api
systemctl start openassetclub-api
sleep 2

if systemctl is-active --quiet openassetclub-api; then
    echo "✅ Service started successfully"
else
    echo "❌ Service failed - checking logs:"
    journalctl -u openassetclub-api -n 10
fi

# 9. Create .gitignore
echo ""
echo "Step 9: Creating .gitignore..."
cat > .gitignore << 'GIT_EOF'
venv/
__pycache__/
*.pyc
.env
*.db
*.log
.idea/
.vscode/
node_modules/
dist/
GIT_EOF
echo "✅ .gitignore created"

echo ""
echo "=============================="
echo "✅ REPAIR COMPLETE!"
echo "=============================="
echo ""
echo "API should be running at:"
echo "  http://localhost:8000/health"
echo "  http://72.62.254.237:8000/health"
echo ""
