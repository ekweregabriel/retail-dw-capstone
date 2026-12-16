# Data Quality Report

## Source Issues & How They Were Handled

* **Duplicate or repeated rows during incremental syncs**
  * **Issue:** Mutable tables (`addresses`, `customers`, `order_items`, `orders`, and `payments`) can have rows updated or re-synced across runs, creating duplicates if not handled properly.
  * **How handled:** Airbyte uses `Incremental | Append + Deduped` with `updated_at` as the cursor and each table's primary key (`address_id`, `customer_id`, `order_item_id`, `order_id`, `payment_id`), while dbt tests check uniqueness and non-null primary keys.

* **Null values, missing keys, or inconsistent formatting**
  * **Issue:** Source records can contain null fields, blank strings, or inconsistent casing/types before reaching analytics models.
  * **How handled:** Staging (`stg_*`) models cast columns consistently and clean basic fields, and dbt tests (`not_null`, `unique`, and foreign-key relationship checks) flag missing required values or broken links.

* **Full-refresh overwrite blocked by dependent dbt views**
  * **Issue:** Running a full-refresh overwrite on `categories` failed in Postgres because dependent dbt objects (`analytics_stg.stg_categories` and `analytics_stg.dim_products`) referenced it.
  * **How handled:** Enabled **Drop tables with CASCADE** in the `retail-dw` destination settings and re-ran `dbt run` and `dbt test` after syncs so dependent views and tables rebuild cleanly.

* **Extra Airbyte sync metadata columns**
  * **Issue:** Connector sync metadata columns can add noise if passed straight into downstream reporting models.
  * **How handled:** Staging models explicitly select clean business columns rather than pulling raw metadata columns unchecked.