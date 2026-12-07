# Couche sémantique Looker au-dessus de la table dbt fct_orders.
# Les métriques sont définies une seule fois ici, pas dans chaque tableau de bord.

view: fct_orders {
  sql_table_name: `challenge-astrafy.astrafy.fct_orders` ;;

  dimension: orders_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.orders_id ;;
  }

  dimension: customers_id {
    type: string
    sql: ${TABLE}.customers_id ;;
  }

  dimension_group: order {
    type: time
    timeframes: [date, week, month, quarter, year]
    datatype: date
    sql: ${TABLE}.date_date ;;
  }

  dimension: order_segmentation {
    label: "Segment client"
    type: string
    sql: ${TABLE}.order_segmentation ;;
  }

  dimension: nb_orders_previous_12m {
    label: "Commandes sur les 12 mois précédents"
    type: number
    sql: ${TABLE}.nb_orders_previous_12m ;;
  }

  measure: orders {
    label: "Commandes"
    type: count_distinct
    sql: ${orders_id} ;;
  }

  measure: customers {
    label: "Clients"
    type: count_distinct
    sql: ${customers_id} ;;
  }

  measure: total_quantity {
    label: "Quantité vendue"
    type: sum
    sql: ${TABLE}.qty_product ;;
  }

  measure: total_net_sales {
    label: "Ventes nettes"
    type: sum
    sql: ${TABLE}.net_sales ;;
    value_format_name: eur
  }

  measure: avg_products_per_order {
    label: "Produits par commande"
    type: average
    sql: ${TABLE}.nb_products ;;
    value_format_name: decimal_1
  }

  measure: average_order_value {
    label: "Panier moyen"
    type: number
    sql: ${total_net_sales} / NULLIF(${orders}, 0) ;;
    value_format_name: eur
  }
}

explore: fct_orders {
  label: "Commandes"
}
