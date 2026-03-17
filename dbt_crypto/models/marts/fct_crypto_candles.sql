with price_metrics as (
    select * from {{ ref('int_price_metrics') }}
)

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
    typical_price,
    rolling_avg_7,
    rolling_high_20,
    rolling_low_20,
    rolling_volume_avg_7

from price_metrics