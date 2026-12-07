-- Une ligne par commande avec le nombre de produits et la quantité totale.

with orders as (
    select * from {{ ref('stg_orders') }}
),

sales as (
    select
        order_id,
        count(distinct products_id) as nb_products,
        sum(qty)                    as qty_product,
        sum(net_sales)              as net_sales
    from {{ ref('stg_sales') }}
    group by order_id
)

select
    orders.orders_id,
    orders.customers_id,
    orders.date_date,
    coalesce(sales.nb_products, 0) as nb_products,
    coalesce(sales.qty_product, 0) as qty_product,
    coalesce(sales.net_sales, 0)   as net_sales
from orders
left join sales on sales.order_id = orders.orders_id
