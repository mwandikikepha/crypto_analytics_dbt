import pandas as pd
import requests
from sqlalchemy import create_engine, text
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

def extract_klines():
    all_data = []
    for symbol in SYMBOLS:
        response = requests.get("https://api.binance.com/api/v3/klines", params={
            "symbol": symbol,
            "interval": "30m",
            "limit": 50
        })
        df = pd.DataFrame(response.json(), columns=[
            "open_time", "open_price", "high_price", "low_price", "close_price",
            "volume", "close_time", "quote_asset_volume", "number_of_trades",
            "taker_buy_base_asset_volume", "taker_buy_quote_asset_volume", "ignore"
        ])
        df["symbol"] = symbol
        all_data.append(df)
        time.sleep(0.3)
        print(f"Fetched klines for {symbol}")

    df = pd.concat(all_data, ignore_index=True)
    df = df.drop(columns=["ignore"])

    numeric_cols = ["open_price", "high_price", "low_price", "close_price", "volume",
                    "quote_asset_volume", "taker_buy_base_asset_volume", "taker_buy_quote_asset_volume"]
    for col in numeric_cols:
        df[col] = pd.to_numeric(df[col], errors="coerce")

    df["number_of_trades"] = pd.to_numeric(df["number_of_trades"], errors="coerce")
    df["open_time"] = pd.to_datetime(df["open_time"], unit="ms", utc=True)
    df["close_time"] = pd.to_datetime(df["close_time"], unit="ms", utc=True)
    df["ingested_at"] = datetime.now(timezone.utc)

    return df

def load_klines(df):
    print(f"Loading {len(df)} rows into raw_binance_klines...")
    symbols = df["symbol"].unique().tolist()
    with engine.begin() as conn:
        conn.execute(text(
            f"DELETE FROM binance_schema.raw_binance_klines WHERE symbol = ANY(:symbols)"
        ), {"symbols": symbols})
    df.to_sql("raw_binance_klines", engine, schema="binance_schema", if_exists="append", index=False)
    print(f"Loaded {len(df)} rows into raw_binance_klines")
    
df = extract_klines()
load_klines(df)