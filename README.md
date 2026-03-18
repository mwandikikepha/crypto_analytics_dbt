# Crypto Market Analytics Pipeline

A production-style ELT data pipeline that pulls live cryptocurrency market data from the Binance API, loads it into PostgreSQL, transforms it using dbt, and visualizes it in Grafana.

---

## Architecture

```
Binance API
     ↓
Python Ingestion Scripts
     ↓
Raw Tables (PostgreSQL / Aiven)
     ↓
dbt Staging Models
     ↓
dbt Intermediate Models
     ↓
dbt Mart Tables
     ↓
Grafana Dashboards
```

---

## Technology Stack

| Tool | Purpose |
|------|---------|
| Python | API extraction and data loading |
| PostgreSQL (Aiven) | Cloud data warehouse |
| dbt Core | Data transformation and modeling |
| Grafana | Dashboard and visualization |
| Git & GitHub | Version control |

---

## Project Structure

```
crypto_pipeline/
├── ingestion/
│   ├── main.py               # Pipeline orchestrator
│   ├── tickers.py            # 24hr ticker + price extraction
│   ├── klines.py             # Candlestick data extraction
│   └── binance_trades.py     # Recent trades extraction
│
├── dbt_crypto/
│   └── models/
│       ├── staging/
│       │   ├── sources.yml
│       │   ├── stg_binance_klines.sql
│       │   ├── stg_binance_tickers.sql
│       │   └── stg_binance_trades.sql
│       ├── intermediate/
│       │   ├── int_price_metrics.sql
│       │   └── int_symbol_volume.sql
│       └── marts/
│           ├── dim_symbols.sql
│           ├── fct_crypto_candles.sql
│           ├── fct_crypto_trades.sql
│           └── mart_daily_market_summary.sql
│
├── sql/
│   └── create_tables.sql     # Raw table DDL
│
├── grafana_visuals/          # Dashboard screenshots
│   ├── ss1.png
│   ├── ss2.png
│   ├── ss3.png
│   ├── ss4.png
│   └── ss5.png
│
└── requirements.txt
```

---

## Data Sources

Data is pulled from the **Binance public REST API** — no authentication required.

| Endpoint | Table | Description |
|----------|-------|-------------|
| `/api/v3/ticker/24hr` | `raw_binance_tickers` | 24hr rolling market stats per symbol |
| `/api/v3/klines` | `raw_binance_klines` | 30-minute candlestick (OHLCV) data |
| `/api/v3/trades` | `raw_binance_trades` | 100 most recent trades per symbol |

Trading pairs tracked — top 30 by volume, dynamically fetched each run.

---

## dbt Modeling Layers

### Staging
Cleans and standardizes raw data. Renames columns, casts types, converts timestamps, removes duplicates and adds derived columns.

| Model | Source |
|-------|--------|
| `stg_binance_tickers` | `raw_binance_tickers` |
| `stg_binance_klines` | `raw_binance_klines` |
| `stg_binance_trades` | `raw_binance_trades` |

### Intermediate
Enriches and aggregates staging data. Calculates rolling metrics, aggregates trade volumes, and joins datasets.

| Model | Description |
|-------|-------------|
| `int_price_metrics` | Rolling averages, typical price, high/low windows |
| `int_symbol_volume` | Hourly trade aggregates with buy/sell pressure |

### Marts
Analytics-ready tables consumed by Grafana.

| Model | Description |
|-------|-------------|
| `dim_symbols` | One row per symbol with latest price snapshot |
| `fct_crypto_candles` | Candlestick fact table with rolling metrics |
| `fct_crypto_trades` | Individual trade transactions |
| `mart_daily_market_summary` | Daily rollup — price, volume, buy/sell pressure |

---

## Setup

### 1. Clone the repository
```bash
git clone https://github.com/your-username/crypto_pipeline.git
cd crypto_pipeline
```

### 2. Create virtual environment and install dependencies
```bash
python -m venv mainenv
source mainenv/bin/activate
pip install -r requirements.txt
```

### 3. Configure environment variables
Create a `.env` file in the root:
```
AIVEN_STRING=postgresql://user:password@host:port/crypto_pipeline?sslmode=require
```

### 4. Create the database tables
Run `setup.py` once to create the schema and raw tables:
```bash
python setup.py
```

### 5. Set up dbt
```bash
pip install dbt-postgres
cd dbt_crypto
dbt debug
```

### 6. Run the pipeline
```bash
cd ingestion
python main.py
```

Runs every 10 minutes — ingests fresh data then immediately runs `dbt run` to transform it.

---

## Grafana Dashboards

Grafana connects directly to PostgreSQL and queries the mart tables.

### Live Prices Table
![Live Prices](grafana_visuals/ss1.png)

### BTC Candlestick Chart
![BTC Candlestick](grafana_visuals/ss2.png)

### Market Dominance by Volume
![Market Dominance](grafana_visuals/ss3.png)

### Top Gainers and Losers
![Top Gainers and Losers](grafana_visuals/ss4.png)

### Price vs Rolling Average
![Price vs Rolling Average](grafana_visuals/ss5.png)

---

## Key Analytics Questions Answered

- What is the latest price of each cryptocurrency?
- Which cryptocurrency has the highest trading volume?
- What is the price volatility for each coin?
- Which trading pair has the largest price movement?
- What is the rolling average price trend for BTC?
- What is the buy vs sell pressure per symbol?
- What percentage of candles are bullish vs bearish?

---

## Requirements

```
pandas
requests
sqlalchemy
psycopg2-binary
python-dotenv
dbt-postgres
```