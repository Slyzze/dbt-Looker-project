-- Table de faits des commandes avec segmentation client au moment de la commande :
--   New       : aucune commande du client dans les 12 mois précédents
--   Returning : 1 à 3 commandes dans les 12 mois précédents
--   VIP       : 4 commandes ou plus dans les 12 mois précédents

with orders as (
    select * from {{ ref('int_order_quantities') }}
),

history as (
    select
        current_order.orders_id,
        count(previous_order.orders_id) as nb_orders_previous_12m
    from orders as current_order
    left join orders as previous_order
        on previous_order.customers_id = current_order.customers_id
       and previous_order.date_date < current_order.date_date
       and previous_order.date_date >= date_sub(current_order.date_date, interval 12 month)
    group by current_order.orders_id
)

select
    orders.orders_id,
    orders.customers_id,
    orders.date_date,
    date_trunc(orders.date_date, month) as order_month,
    orders.nb_products,
    orders.qty_product,
    orders.net_sales,
    history.nb_orders_previous_12m,
    case
        when history.nb_orders_previous_12m = 0 then 'New'
        when history.nb_orders_previous_12m between 1 and 3 then 'Returning'
        else 'VIP'
    end as order_segmentation
from orders
inner join history using (orders_id)
