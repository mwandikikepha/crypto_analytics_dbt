with trades as (
    select * from {{ ref('stg_binance_trades') }}
),

tickers as (
    select * from {{ ref('stg_binance_ticker') }}
),

trade_aggregates as (
    select
        symbol,
        date_trunc('hour', trade_time)      as trade_hour,
        count(*)                            as total_trades,
        sum(trade_value)                    as total_trade_value,
        sum(qty)                            as total_qty,
        round(avg(price), 8)                as avg_price,
        min(price)                          as min_price,
        max(price)                          as max_price,
        sum(case when trade_side = 'buy'  then trade_value else 0 end) as buy_volume,
        sum(case when trade_side = 'sell' then trade_value else 0 end) as sell_volume
    from trades
    group by symbol, date_trunc('hour', trade_time)
),

joined as (
    select
        t.symbol,
        t.trade_hour,
        t.total_trades,
        t.total_trade_value,
        t.total_qty,
        t.avg_price,
        t.min_price,
        t.max_price,
        t.buy_volume,
        t.sell_volume,

    -- buy vs sell pressure
        round(t.buy_volume / nullif(t.total_trade_value, 0) * 100, 2) as buy_pressure_percent,

    -- 24hr stats from tickers
        tk.volume               as volume_24hr,
        tk.quote_volume         as quote_volume_24hr,
        tk.price_change_percent as price_change_percent_24hr,
        tk.high_price           as high_24hr,
        tk.low_price            as low_24hr

    from trade_aggregates t
    left join tickers tk on t.symbol = tk.symbol
)

select * from joined