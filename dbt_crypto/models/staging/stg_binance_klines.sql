with source as (
    select * from {{ source('binance_schema', 'raw_binance_klines') }}
),

cleaned as (
    select
        symbol,
        open_time,
        close_time,
        open_price,
        high_price,
        low_price,
        close_price,
        volume,
        quote_asset_volume,
        number_of_trades,
        taker_buy_base_asset_volume,
        taker_buy_quote_asset_volume,
        ingested_at,

        high_price - low_price                                  as candle_range,
        close_price - open_price                                as candle_movement,
        round((close_price - open_price) / open_price * 100, 4) as candle_change_percent,

        case
            when close_price >= open_price then 'bullish'
            else 'bearish'
        end as candle_direction,

        row_number() over (
            partition by symbol, open_time
            order by ingested_at desc
        ) as row_num

    from source
    where symbol is not null
      and open_price is not null
      and open_price > 0
)

select * from cleaned
where row_num = 1