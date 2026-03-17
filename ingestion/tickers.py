import pandas as pd
import requests
from sqlalchemy import create_engine, text
from dotenv import load_dotenv
import os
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

def extract_tickers():
    response = requests.get("https://api.binance.com/api/v3/ticker/24hr")
    
    df = pd.DataFrame(response.json())
    df = df[df["symbol"].isin(SYMBOLS)]
    df = df.rename(columns={
        "priceChange": "price_change",
        "priceChangePercent": "price_change_percent",
        "weightedAvgPrice": "weighted_avg_price",
        "prevClosePrice": "prev_close_price",
        "lastPrice": "last_price",
        "lastQty": "last_qty",
        "bidPrice": "bid_price",
        "askPrice": "ask_price",
        "openPrice": "open_price",
        "highPrice": "high_price",
        "lowPrice": "low_price",
        "quoteVolume": "quote_volume",
        "openTime": "open_time",
        "closeTime": "close_time",
        "firstId": "first_trade_id",
        "lastId": "last_trade_id",
        "count": "trade_count"
    })

    numeric_cols = ["price_change", "price_change_percent", "weighted_avg_price",
                    "prev_close_price", "last_price", "last_qty", "bid_price",
                    "ask_price", "open_price", "high_price", "low_price",
                    "volume", "quote_volume"]
    for col in numeric_cols:
        df[col] = pd.to_numeric(df[col], errors="coerce")

    df["open_time"] = pd.to_datetime(df["open_time"], unit="ms", utc=True)
    df["close_time"] = pd.to_datetime(df["close_time"], unit="ms", utc=True)
    df["ingested_at"] = datetime.now(timezone.utc)

    return df[["symbol", "price_change", "price_change_percent", "weighted_avg_price",
               "prev_close_price", "last_price", "last_qty", "bid_price", "ask_price",
               "open_price", "high_price", "low_price", "volume", "quote_volume",
               "open_time", "close_time", "first_trade_id", "last_trade_id",
               "trade_count", "ingested_at"]]

def load_tickers(df):
   # To avoid duplicates, we can delete existing records for the same symbols and date before inserting new data
    with engine.begin() as conn:
        conn.execute(text("""
            DELETE FROM binance_schema.raw_binance_tickers
            WHERE DATE(ingested_at) = CURRENT_DATE
        """))
    df.to_sql("raw_binance_tickers", engine, schema="binance_schema", if_exists="append", index=False)
    print(f"Loaded {len(df)} rows into raw_binance_tickers")

df = extract_tickers()
load_tickers(df)