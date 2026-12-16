# Online Retail Data Platform (`retail_dw`)

End-to-end data pipeline extracting transactional retail data from a read-only Supabase PostgreSQL `shop` schema into a warehouse staging layer and transforming it with **dbt Core** into an analytics star schema.

## Architecture

```text
Source DB (Supabase PostgreSQL, schema: shop) [read-only]
        |
        |  Extract + Load (Python / Airbyte - full + incremental on updated_at)
        v
Warehouse Staging Schema (raw copies of source tables)
        |
        |  dbt Core (staging -> marts + tests)
        v
Warehouse Analytics Schema (star schema: dimensions & facts)
        |
        v
SQL Analysis (5 core business metrics)


\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\

```

## Extract & Load Approach

* **Chosen approach:** I used Airbyte Cloud (`supabase-shop-source -> retail-dw`) to pull tables from the read-only Supabase PostgreSQL `shop` schema (`usr_readonly...` over the pooler) into the warehouse so sync runs, cursors, and history are tracked in one place.
* **Full vs. incremental syncs:** Small reference/catalog tables (`categories` and `products`) use **Full refresh | Overwrite**. Changing/transactional tables (`addresses`, `customers`, `order_items`, `orders`, and `payments`) use **Incremental | Append + Deduped** with `updated_at` as the cursor and each table's primary key (`address_id`, `customer_id`, `order_item_id`, `order_id`, `payment_id`) so re-runs do not create duplicate rows.
* **Failure handling & recovery:** When a full-refresh sync failed because Postgres blocked dropping `categories` while dependent dbt views (`analytics_stg.stg_categories` and `analytics_stg.dim_products`) existed, I enabled **Drop tables with CASCADE** in the `retail-dw` destination settings, re-ran Airbyte until all 7 streams succeeded, and ran `dbt run` and `dbt test` to rebuild the dependent objects.
* **Airbyte metadata in staging:** Airbyte adds internal sync metadata columns to loaded tables, so staging (`stg_*`) models select only the clean business fields needed for downstream transformations.

## Warehouse ERD

See `docs/warehouse_erd.md` for full table definitions, grain notes, and key relationships.

```mermaid
erDiagram
    dim_customers ||--o{ fct_orders : places
    dim_customers ||--o{ fct_order_items : buys
    dim_products ||--o{ fct_order_items : included_in
    fct_orders ||--|{ fct_order_items : contains
```

## Setup & How to Run

1. Open PowerShell in the project folder, activate the virtual environment (`.venv`), and move into `retail_dw`:
   ```powershell
   .\.venv\Scripts\Activate.ps1
   cd retail_dw
   ```
2. Run the ingestion connection (`supabase-shop-source -> retail-dw`) in Airbyte Cloud.
3. Build models, run tests, and generate docs in dbt:
   ```powershell
   dbt run
   dbt test
   dbt docs generate
   ```
4. Run the five SQL queries in `sql/analysis_queries.sql` against the mart tables for reporting[cite: 2, 3, 5, 6, 7].