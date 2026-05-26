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
    return {"message": "Welcome to OpenAssetClub API", "status": "online"}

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
            "win_rate": 62.2,
            "monthly_return": 12.5
        }
    }

@app.get("/api/trades")
async def get_trades():
    return {
        "status": "success",
        "trades": [
            {"id": 1, "entry": 45000, "exit": 45500, "quantity": 0.1, "profit": 50},
            {"id": 2, "entry": 45500, "exit": 46000, "quantity": 0.1, "profit": 50},
            {"id": 3, "entry": 46000, "exit": 45900, "quantity": 0.1, "profit": -10},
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
