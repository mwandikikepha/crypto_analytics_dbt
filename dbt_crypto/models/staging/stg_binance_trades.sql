with source as (
    select * from {{ source('binance_schema', 'raw_binance_trades') }}
),

cleaned as (
    select
        trade_id,
        symbol,
        price,
        qty,
        quote_qty,
        trade_time,
        is_buyer_maker,
        is_best_match,
        ingested_at,

        round(price * qty, 8) as trade_value,

        case
            when is_buyer_maker = false then 'buy'
            else 'sell'
        end as trade_side,

        row_number() over (
            partition by symbol, trade_id
            order by ingested_at desc
        ) as row_num

    from source
    where trade_id is not null
      and price is not null
      and price > 0
      and qty > 0
)

select * from cleaned
where row_num = 1