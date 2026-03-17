with trades as (
    select * from {{ ref('stg_binance_trades') }}
)

select
    trade_id,
    symbol,
    price,
    qty,
    quote_qty,
    trade_value,
    trade_side,
    trade_time,
    date_trunc('hour', trade_time)  as trade_hour,
    date_trunc('day', trade_time)   as trade_date

from trades