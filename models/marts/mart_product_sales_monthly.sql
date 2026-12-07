-- Ventes mensuelles par produit : quantités et chiffre d'affaires net.

select
    date_trunc(orders.date_date, month) as order_month,
    sales.products_id,
    count(distinct sales.order_id)      as nb_orders,
    sum(sales.qty)                      as total_quantity,
    sum(sales.net_sales)                as total_net_sales
from {{ ref('stg_sales') }} as sales
inner join {{ ref('stg_orders') }} as orders
    on sales.order_id = orders.orders_id
group by 1, 2
