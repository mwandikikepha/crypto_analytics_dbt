with klines as (
    select * from {{ ref('stg_binance_klines') }}
),

price_metrics as (
    select
        symbol,
        open_time,
        close_time,
        open_price,
        high_price,
        low_price,
        close_price,
        volume,
        number_of_trades,
        candle_direction,
        candle_change_percent,
        candle_range,

    -- average price for the candle
        round((high_price + low_price + close_price) / 3, 8)    as typical_price,

    -- 7 candle rolling average close price (7 x 30min = 3.5 hours)
        round(avg(close_price) over (
            partition by symbol
            order by open_time
            rows between 6 preceding and current row
        ), 8)                                                    as rolling_avg_7,

    -- highest price in last 20 candles
        max(high_price) over (
            partition by symbol
            order by open_time
            rows between 19 preceding and current row
        )                                                        as rolling_high_20,

    -- lowest price in last 20 candles
        min(low_price) over (
            partition by symbol
            order by open_time
            rows between 19 preceding and current row
        )                                                        as rolling_low_20,

    -- volume moving average over 7 candles
        round(avg(volume) over (
            partition by symbol
            order by open_time
            rows between 6 preceding and current row
        ), 8)                                                    as rolling_volume_avg_7

    from klines
)

select * from price_metrics