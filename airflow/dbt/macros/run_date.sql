{% macro run_date() -%}
    {#-
      The earliest bronze folder (event_date) an incremental silver run reads.

      Defaults to yesterday, in UTC like the event_date folders, relative to when
      the run started. Override it to replay from an earlier day, for example
      after the S3 sink was down and wrote late files into older folders:

          dbt run --vars '{run_date: 2026-11-26}'

      Replaying from an earlier date is always safe. The silver filter is
      event_date >= run_date, so a replay also reads every later event, and each
      row still ends up at its newest version.
    -#}
    {{- var('run_date', (run_started_at - modules.datetime.timedelta(days=1)).strftime('%Y-%m-%d')) -}}
{%- endmacro %}
