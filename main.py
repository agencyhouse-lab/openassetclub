from fastapi import FastAPI
from datetime import datetime

app = FastAPI(
    title="OpenAssetClub API",
    version="1.0.0",
    docs_url="/docs"
)

@app.get("/")
async def root():
    return {"message": "Welcome to OpenAssetClub", "status": "online"}

@app.get("/health")
async def health():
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
            {"id": 1, "name": "RSI Bot", "type": "RSI", "status": "ACTIVE"},
            {"id": 2, "name": "MACD Bot", "type": "MACD", "status": "ACTIVE"},
            {"id": 3, "name": "Grid Bot", "type": "GRID", "status": "ACTIVE"},
            {"id": 4, "name": "EMA Bot", "type": "EMA", "status": "INACTIVE"},
            {"id": 5, "name": "Momentum Bot", "type": "MOMENTUM", "status": "ACTIVE"}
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
            {"id": 2, "entry": 45500, "exit": 46000, "profit": 500}
        ]
    }

@app.get("/api/markets/{symbol}")
async def get_market_data(symbol: str):
    return {
        "status": "success",
        "symbol": symbol,
        "price": 45000,
        "change_24h": 2.5
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
