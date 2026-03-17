with candles as (
    select * from {{ ref('fct_crypto_candles') }}
),

volume as (
    select * from {{ ref('int_symbol_volume') }}
),

daily_candles as (
    select
        symbol,
        date_trunc('day', open_time)        as trade_date,
        round(avg(close_price), 8)          as avg_close_price,
        round(avg(typical_price), 8)        as avg_typical_price,
        max(high_price)                     as daily_high,
        min(low_price)                      as daily_low,
        max(high_price) - min(low_price)    as daily_range,
        sum(volume)                         as total_volume,
        sum(number_of_trades)               as total_trades,
        round(avg(candle_change_percent), 4) as avg_candle_change,

    -- % of candles that were bullish
        round(
            sum(case when candle_direction = 'bullish' then 1 else 0 end)::numeric
            / count(*) * 100
        , 2)                                as bullish_candle_percent

    from candles
    group by symbol, date_trunc('day', open_time)
),

daily_volume as (
    select
        symbol,
        date_trunc('day', trade_hour)       as trade_date,
        round(avg(buy_pressure_percent), 2) as avg_buy_pressure,
        sum(total_trade_value)              as total_trade_value,
        sum(buy_volume)                     as total_buy_volume,
        sum(sell_volume)                    as total_sell_volume
    from volume
    group by symbol, date_trunc('day', trade_hour)
)

select
    dc.symbol,
    dc.trade_date,
    dc.avg_close_price,
    dc.avg_typical_price,
    dc.daily_high,
    dc.daily_low,
    dc.daily_range,
    dc.total_volume,
    dc.total_trades,
    dc.avg_candle_change,
    dc.bullish_candle_percent,
    dv.avg_buy_pressure,
    dv.total_trade_value,
    dv.total_buy_volume,
    dv.total_sell_volume

from daily_candles dc
left join daily_volume dv
    on dc.symbol = dv.symbol
    and dc.trade_date = dv.trade_date