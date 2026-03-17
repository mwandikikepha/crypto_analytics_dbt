with tickers as (
    select * from {{ ref('stg_binance_ticker') }}
),

-- get the latest snapshot per symbol
latest as (
    select
        symbol,
        row_number() over (
            partition by symbol
            order by ingested_at desc
        ) as row_num
    from tickers
),

latest_tickers as (
    select t.*
    from tickers t
    inner join latest l
        on t.symbol = l.symbol
        and l.row_num = 1
)

select
    symbol,

-- split symbol into base and quote asset
    replace(symbol, 'USDT', '')     as base_asset,
    'USDT'                          as quote_asset,

    last_price,
    open_price,
    high_price,
    low_price,
    volume,
    quote_volume,
    price_change,
    price_change_percent,
    volatility_percent,
    trade_count,
    ingested_at                     as last_updated

from latest_tickers