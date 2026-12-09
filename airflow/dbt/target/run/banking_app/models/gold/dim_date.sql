
  
    
    
    create  table
      "warehouse"."main_gold"."dim_date__dbt_tmp"
  
    as (
      

-- One row per calendar day, for grouping and filtering facts by day, week,
-- month or year without every query repeating the date arithmetic. Facts join
-- on their date columns: fct_ledger_entries.entry_date, fct_login_events.event_date.
--
-- Runs from dim_date_start to a year past today, and is rebuilt in full each
-- run (about a thousand rows), so the end date keeps moving forward on its own.
-- Pass an earlier start if you load older data:
--     dbt run --vars '{dim_date_start: 2020-01-01}'

with days as (
    select cast(range as date) as date_day
    from range(
        date '2025-01-01',
        current_date + interval 366 day,
        interval 1 day
    )
)

select date_day
    , year(date_day) as year
    , quarter(date_day) as quarter
    , month(date_day) as month
    , monthname(date_day) as month_name
    , strftime(date_day, '%Y-%m') as year_month
    , cast(date_trunc('month', date_day) as date) as month_start
    -- ISO weeks start on Monday. Days at the turn of the year can belong to the
    -- previous or next year's weeks (2025-12-29 is week 1 of 2026), so group
    -- weeks by iso_year and iso_week, never by year and iso_week.
    , cast(date_trunc('week', date_day) as date) as week_start
    , isoyear(date_day) as iso_year
    , week(date_day) as iso_week
    , day(date_day) as day_of_month
    , dayofyear(date_day) as day_of_year
    -- 1 = Monday ... 7 = Sunday
    , isodow(date_day) as day_of_week
    , dayname(date_day) as day_name
    , isodow(date_day) in (6, 7) as is_weekend
    , date_day = last_day(date_day) as is_month_end
from days
    );
  
    
  