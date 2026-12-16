# Warehouse ERD & Model Design

## Star Schema Diagram

```mermaid
erDiagram
    dim_customers ||--o{ fct_orders : places
    dim_customers ||--o{ fct_order_items : buys
    dim_products ||--o{ fct_order_items : included_in
    fct_orders ||--|{ fct_order_items : contains