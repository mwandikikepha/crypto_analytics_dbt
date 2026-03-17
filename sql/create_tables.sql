CREATE DATABASE crypto_pipeline;

\c crypto_pipeline;

CREATE SCHEMA IF NOT EXISTS binance_schema;

-- 24hr ticker 
CREATE TABLE IF NOT EXISTS binance_schema.raw_binance_tickers (
    symbol                  VARCHAR(20),
    price_change            NUMERIC(20, 8),
    price_change_percent    NUMERIC(10, 4),
    weighted_avg_price      NUMERIC(20, 8),
    prev_close_price        NUMERIC(20, 8),
    last_price              NUMERIC(20, 8),
    last_qty                NUMERIC(20, 8),
    bid_price               NUMERIC(20, 8),
    ask_price               NUMERIC(20, 8),
    open_price              NUMERIC(20, 8),
    high_price              NUMERIC(20, 8),
    low_price               NUMERIC(20, 8),
    volume                  NUMERIC(30, 8),
    quote_volume            NUMERIC(30, 8),
    open_time               TIMESTAMP WITH TIME ZONE,
    close_time              TIMESTAMP WITH TIME ZONE,
    first_trade_id          BIGINT,
    last_trade_id           BIGINT,
    trade_count             INTEGER,
    ingested_at             TIMESTAMP WITH TIME ZONE
);

-- Candlestick data 
CREATE TABLE IF NOT EXISTS binance_schema.raw_binance_klines (
    symbol                          VARCHAR(20),
    open_time                       TIMESTAMP WITH TIME ZONE,
    open_price                      NUMERIC(20, 8),
    high_price                      NUMERIC(20, 8),
    low_price                       NUMERIC(20, 8),
    close_price                     NUMERIC(20, 8),
    volume                          NUMERIC(30, 8),
    close_time                      TIMESTAMP WITH TIME ZONE,
    quote_asset_volume              NUMERIC(30, 8),
    number_of_trades                INTEGER,
    taker_buy_base_asset_volume     NUMERIC(30, 8),
    taker_buy_quote_asset_volume    NUMERIC(30, 8),
    ingested_at                     TIMESTAMP WITH TIME ZONE,

    CONSTRAINT uq_klines_symbol_open_time UNIQUE (symbol, open_time)
);

-- Individual trades 
CREATE TABLE IF NOT EXISTS binance_schema.raw_binance_trades (
    trade_id            BIGINT,
    symbol              VARCHAR(20),
    price               NUMERIC(20, 8),
    qty                 NUMERIC(20, 8),
    quote_qty           NUMERIC(20, 8),
    trade_time          TIMESTAMP WITH TIME ZONE,
    is_buyer_maker      BOOLEAN,
    is_best_match       BOOLEAN,
    ingested_at         TIMESTAMP WITH TIME ZONE,

    CONSTRAINT uq_trades_symbol_trade_id UNIQUE (symbol, trade_id)
);