import pandas as pd
import requests
from sqlalchemy import create_engine
from dotenv import load_dotenv
import os
import time
from datetime import datetime, timezone

load_dotenv()
engine = create_engine(os.getenv("CONN"))

def get_all_symbols():
    response = requests.get("https://api.binance.com/api/v3/ticker/24hr")
    data = response.json()
    usdt_pairs = [s for s in data if s["symbol"].endswith("USDT")]
    sorted_pairs = sorted(usdt_pairs, key=lambda x: float(x["quoteVolume"]), reverse=True)
    return [s["symbol"] for s in sorted_pairs[:30]]

SYMBOLS = get_all_symbols()

def extract_trades():
    all_data = []
    for symbol in SYMBOLS:
        response = requests.get("https://api.binance.com/api/v3/trades", params={
            "symbol": symbol,
            "limit": 30
        })
        df = pd.DataFrame(response.json())
        df = df.rename(columns={
            "id": "trade_id",
            "qty": "qty",
            "quoteQty": "quote_qty",
            "time": "trade_time",
            "isBuyerMaker": "is_buyer_maker",
            "isBestMatch": "is_best_match"
        })
        df["symbol"] = symbol
        all_data.append(df)
        time.sleep(0.3)
        print(f"Fetched trades for {symbol}")

    df = pd.concat(all_data, ignore_index=True)

    for col in ["price", "qty", "quote_qty"]:
        df[col] = pd.to_numeric(df[col], errors="coerce")

    df["trade_time"] = pd.to_datetime(df["trade_time"], unit="ms", utc=True)
    df["ingested_at"] = datetime.now(timezone.utc)

    return df[["trade_id", "symbol", "price", "qty", "quote_qty",
               "trade_time", "is_buyer_maker", "is_best_match", "ingested_at"]]

def load_trades(df):
    df.to_sql("raw_binance_trades", engine, schema="binance_schema", if_exists="append", index=False)
    print(f"Loaded {len(df)} rows into raw_binance_trades")

df = extract_trades()
load_trades(df)