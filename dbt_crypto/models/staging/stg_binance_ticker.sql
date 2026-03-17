with source as (
    select * from {{ source('binance_schema', 'raw_binance_tickers') }}
),

cleaned as (
    select
        symbol,
        price_change,
        price_change_percent,
        weighted_avg_price,
        prev_close_price,
        last_price,
        last_qty,
        bid_price,
        ask_price,
        open_price,
        high_price,
        low_price,
        volume,
        quote_volume,
        open_time,
        close_time,
        first_trade_id,
        last_trade_id,
        trade_count,
        ingested_at,

    -- derived columns
        high_price - low_price                          as price_range,
        round(last_price - open_price, 8)               as price_movement,
        round((high_price - low_price) / open_price * 100, 4) as volatility_percent

    from source
    where symbol is not null
      and last_price is not null
      and last_price > 0
)

select * from cleaned