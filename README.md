# Ventes e-commerce : dbt, BigQuery et Looker

![dbt](https://img.shields.io/badge/dbt-Core-FF694B?logo=dbt&logoColor=white)
![BigQuery](https://img.shields.io/badge/BigQuery-669DF6?logo=googlebigquery&logoColor=white)
![Looker](https://img.shields.io/badge/Looker-LookML-4285F4?logo=looker&logoColor=white)

Challenge BI Engineer (Astrafy) : modéliser les commandes et les ventes d'un site e-commerce dans BigQuery avec dbt, segmenter les clients et publier un tableau de bord.

**Tableau de bord : [Looker Studio](https://lookerstudio.google.com/reporting/22194c92-6f61-49b2-95e8-aedabf0e2ca6)**

## Lineage

```mermaid
flowchart LR
    O[(Astrafy.Orders)] --> SO[stg_orders]
    S[(Astrafy.Sales)] --> SS[stg_sales]
    SO --> I[int_order_quantities]
    SS --> I
    I --> F[fct_orders<br/>segmentation New / Returning / VIP]
    SO --> M[mart_product_sales_monthly]
    SS --> M
    F --> L[LookML fct_orders]
    F --> D[Looker Studio]
    M --> D
```

## Modèles

| Modèle | Grain | Rôle |
|---|---|---|
| `stg_orders`, `stg_sales` | commande, ligne de vente | Typage des sources BigQuery |
| `int_order_quantities` | commande | Nombre de produits, quantité et ventes nettes par commande |
| `fct_orders` | commande | Segmentation du client au moment de la commande, sur une fenêtre glissante de 12 mois |
| `mart_product_sales_monthly` | produit × mois | Quantités et ventes nettes |

### Règle de segmentation

| Segment | Commandes du client dans les 12 mois précédant la commande |
|---|---|
| New | 0 |
| Returning | 1 à 3 |
| VIP | 4 ou plus |

La segmentation est calculée **à la date de chaque commande** et non à date d'aujourd'hui : un client peut être New en janvier puis VIP en décembre, ce qui permet de suivre la montée en fidélité.

## Qualité

- Tests de source et de modèle : unicité et non-nullité des clés, intégrité référentielle ventes → commandes, valeurs acceptées pour le segment
- Exposure dbt vers le tableau de bord Looker Studio, pour voir son impact dans le lineage
- Couche sémantique LookML (`lookml/fct_orders.view.lkml`) : commandes, clients, quantités, panier moyen, produits par commande définis une seule fois

## Questions métier

Les requêtes SQL de `analyses/business_questions.sql` répondent aux questions du challenge : commandes en 2023, commandes par mois, produits moyens par commande, quantités par commande en 2022-2023 et segmentation des commandes.

## Lancer le projet

```bash
pip install dbt-bigquery
cp profiles.example.yml ~/.dbt/profiles.yml   # adapter le projet GCP
dbt build                                     # modèles + tests
dbt docs generate && dbt docs serve           # documentation et lineage
```

---
Virgile Gasnier · Analytics Engineer · [Portfolio](https://slyzze.github.io)
