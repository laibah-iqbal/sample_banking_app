{% macro external_account_id() -%}
    {#-
      The account_id given to ledger entries booked against an IBAN this bank
      doesn't hold, such as the receiving side of a transfer out. dim_accounts
      needs a matching "External account" row with this id, so that joins from
      the facts never drop those entries.
    -#}
    cast('00000000-0000-0000-0000-000000000000' as uuid)
{%- endmacro %}
