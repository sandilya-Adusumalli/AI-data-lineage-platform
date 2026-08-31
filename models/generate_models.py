"""
generate_models.py
Programmatically generates 50+ dbt-style .sql model files across four
layers (raw -> staging -> intermediate -> marts), each referencing its
upstream dependencies with dbt's `{{ ref('model_name') }}` macro, so
the repo contains real, readable SQL lineage artifacts rather than a
lineage graph defined only in Python.

Layer structure (mirrors a realistic warehouse):
  raw (5)          — one per source system
  staging (15)     — 1:1 cleaning layer on top of raw
  intermediate (20)— joins/aggregations across staging + other intermediates
  marts (10)       — final business-facing tables, consumed by dashboards

Also writes `dashboards.yml`, mapping 5 BI dashboards to the mart
models they query — these are the true "leaf" nodes of the lineage
graph for impact-analysis purposes.
"""
import random
from pathlib import Path

import yaml

random.seed(3)
MODELS_DIR = Path(__file__).resolve().parent
for sub in ["raw", "staging", "intermediate", "marts"]:
    (MODELS_DIR / sub).mkdir(exist_ok=True)

RAW_SOURCES = ["customers", "orders", "products", "payments", "web_events"]

STAGING = [f"stg_{src}" for src in RAW_SOURCES] + [
    "stg_customers_geo", "stg_orders_returns", "stg_products_categories",
    "stg_payments_refunds", "stg_web_events_sessions",
    "stg_customers_segments", "stg_orders_discounts", "stg_products_pricing",
    "stg_payments_disputes", "stg_web_events_funnels",
]

INTERMEDIATE = [
    "int_customer_orders", "int_customer_lifetime_value", "int_order_line_items",
    "int_order_fulfillment", "int_product_performance", "int_product_inventory",
    "int_payment_reconciliation", "int_payment_fraud_signals",
    "int_session_attribution", "int_session_conversion",
    "int_customer_churn_signals", "int_customer_segments_enriched",
    "int_order_returns_analysis", "int_discount_effectiveness",
    "int_category_performance", "int_geo_sales_rollup",
    "int_refund_analysis", "int_dispute_resolution",
    "int_funnel_dropoff", "int_customer_support_load",
]

MARTS = [
    "customer_dim", "orders_fact", "revenue_fact", "product_dim",
    "risk_features", "marketing_attribution_fact", "churn_prediction_features",
    "finance_reconciliation_mart", "support_ops_mart", "executive_kpi_mart",
]


def _weighted_upstream(pool, k_range=(1, 3)):
    k = random.randint(*k_range)
    return random.sample(pool, k=min(k, len(pool)))


def _write_model(subdir: str, name: str, upstream: list[str]):
    refs = "\n".join([f"-- depends_on: {{{{ ref('{u}') }}}}" for u in upstream])
    from_clause = f"{{{{ ref('{upstream[0]}') }}}}" if upstream else f"source('raw', '{name.replace('stg_', '')}')"
    join_clauses = "\n".join(
        [f"LEFT JOIN {{{{ ref('{u}') }}}} ON {name}.id = {u}.id" for u in upstream[1:]]
    )
    sql = f"""{refs}

SELECT
    *
FROM {from_clause}
{join_clauses}
"""
    (MODELS_DIR / subdir / f"{name}.sql").write_text(sql)


def build():
    # Raw layer — no dependencies, represents source-conformed tables
    for src in RAW_SOURCES:
        _write_model("raw", f"raw_{src}", [])

    # Staging — each depends on exactly one raw table (its namesake or closest source)
    for stg in STAGING:
        base = stg.replace("stg_", "").split("_")[0]
        matching_raw = [f"raw_{s}" for s in RAW_SOURCES if s.startswith(base)]
        upstream = matching_raw if matching_raw else [f"raw_{random.choice(RAW_SOURCES)}"]
        _write_model("staging", stg, upstream)

    # Intermediate — depends on 1-3 staging models (some also depend on other intermediates, added after)
    for i, intr in enumerate(INTERMEDIATE):
        upstream = _weighted_upstream(STAGING, (1, 3))
        _write_model("intermediate", intr, upstream)

    # Add cross-intermediate dependencies for realistic depth (rewrite a few)
    for intr in random.sample(INTERMEDIATE, 6):
        others = [m for m in INTERMEDIATE if m != intr]
        upstream = _weighted_upstream(STAGING, (1, 2)) + _weighted_upstream(others, (1, 2))
        _write_model("intermediate", intr, upstream)

    # Marts — depend on 2-4 intermediate models
    for mart in MARTS:
        upstream = _weighted_upstream(INTERMEDIATE, (2, 4))
        _write_model("marts", mart, upstream)

    # Dashboards — terminal consumers of marts (not SQL models, but graph leaves)
    dashboards = {
        "Executive Revenue Dashboard": random.sample(MARTS, 2),
        "Customer Churn Dashboard": random.sample(MARTS, 2),
        "Risk & Fraud Dashboard": random.sample(MARTS, 2),
        "Marketing Attribution Dashboard": random.sample(MARTS, 2),
        "Finance Ops Dashboard": random.sample(MARTS, 2),
    }
    (MODELS_DIR / "dashboards.yml").write_text(yaml.dump(dashboards, sort_keys=False))

    total_models = len(RAW_SOURCES) + len(STAGING) + len(INTERMEDIATE) + len(MARTS)
    print(f"Generated {total_models} SQL models "
          f"({len(RAW_SOURCES)} raw, {len(STAGING)} staging, "
          f"{len(INTERMEDIATE)} intermediate, {len(MARTS)} marts) "
          f"and {len(dashboards)} dashboards.")


if __name__ == "__main__":
    build()
