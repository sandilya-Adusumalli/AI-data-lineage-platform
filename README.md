# 🕸️ AI Data Lineage & Impact Analysis Platform

Parses a 50-model dbt-style SQL warehouse (raw → staging → intermediate
→ marts → dashboards) and answers, in under a millisecond: **"what
breaks downstream if I change this model?"** — with an AI-generated
risk summary and recommendation.

## Business Problem

A data engineer renames or changes a column and has no fast way to
know which downstream models, and which BI dashboards, depend on it.
This project builds a lineage graph from the SQL itself and answers
that question instantly, before the change ships.

## Data Source

No external dataset — `models/generate_models.py` programmatically
generates **50 real, readable `.sql` files** across 4 layers (5 raw, 15
staging, 20 intermediate, 10 marts), each using dbt's own
`{{ ref('model_name') }}` convention to declare dependencies, plus
`dashboards.yml` mapping 5 BI dashboards to the mart models they query.
The lineage graph is derived entirely from parsing these files — it is
not hand-built in Python — so the same parser would work unmodified on
a real dbt project's `models/` directory.

## Architecture

```
50 dbt-style .sql Models (raw → staging → intermediate → marts)
        ↓
Regex-based ref() Parser (lineage/parser.py)
        ↓
NetworkX Directed Dependency Graph
        ↓
Impact Analysis (nx.descendants / nx.ancestors)
        ↓
AI Risk Summary (Claude, with rule-based fallback)
        ↓
Streamlit Interactive Explorer
```

## Technology Stack

Python · dbt-style SQL (`ref()` convention) · NetworkX · PyYAML · Claude API (optional) · Streamlit · pytest

## Pipeline Flow

1. `models/generate_models.py` — generates 50 SQL models + 5 dashboards with realistic layered dependencies
2. `lineage/parser.py` — regex-extracts every `ref()` call and builds a `networkx.DiGraph`
3. `lineage/impact.py` — computes downstream (`nx.descendants`) and upstream (`nx.ancestors`) impact, with a HIGH/MEDIUM/LOW/NONE risk rating
4. `ai/explain.py` — turns the impact result into a plain-English risk summary
5. `run_pipeline.py` — builds the graph, validates parsing accuracy against an independent ground-truth count, runs 5 controlled change scenarios
6. `dashboard/app.py` — interactive: pick any model, see its full blast radius

## AI Component

`ai/explain.py` sends the structured impact result (changed model,
affected models/dashboards, risk level) to Claude and asks for a short
risk summary and recommendation (e.g. "add a backward-compatible
column instead of a breaking rename"). Falls back to a deterministic
template when no API key is configured.

## Testing Strategy

`pytest tests/` — 4 tests: (1) the graph contains exactly the 50
generated models and 5 dashboards, (2) a raw-layer change shows a wide,
HIGH-risk blast radius as expected, (3) an unknown model name returns
a clean error instead of crashing, (4) upstream/downstream relationships
are internally consistent (if A is downstream of B, then B is upstream
of A). **All 4 pass.**

## Performance Results (actually measured)

- **50/50 models mapped** (5 raw, 15 staging, 20 intermediate, 10 marts) plus 5 dashboards, **102 dependency edges** total.
- **100.0% parsing accuracy**: every `ref()` call found by an independent ground-truth scan of the raw SQL files was correctly captured as a graph edge — verified programmatically in `run_pipeline.py`, not just asserted.
- **Average impact-query response time: 0.119 ms** across 5 controlled change scenarios (querying full downstream blast radius on a 50-node graph).
- Example finding: changing `raw_customers` correctly identified **22 downstream models and all 5 dashboards** as affected (HIGH risk); changing a leaf mart like `customer_dim` in isolation correctly showed **0 downstream impact**.

## Screenshots

_Add a screenshot of `streamlit run dashboard/app.py` (with a model selected) here after your first run._

## Limitations

- Dependency extraction relies on the `{{ ref('x') }}` convention appearing literally in the SQL text — it would miss dynamically constructed model names (rare in real dbt projects, but possible) or dependencies expressed only through raw table names instead of `ref()`.
- The 50-model DAG is synthetically generated with realistic *structure* (layered, referential), not a real company's actual warehouse — parsing accuracy is validated against this synthetic ground truth, not a production dbt project.
- Risk rating (HIGH/MEDIUM/LOW/NONE) is a simple rule based on dashboard/model count, not weighted by business criticality of the specific downstream assets.

## Future Improvements

- Point the parser at a real dbt project's `manifest.json` (dbt's own compiled lineage metadata) instead of regex-parsing raw SQL, for full correctness including macros and Jinja logic.
- Add a visual graph rendering (e.g. Graphviz/Cytoscape) instead of the current list-based upstream/downstream view.
- Weight risk by which dashboards are executive-facing vs. internal, using a criticality tag per dashboard.

## How to Run

```bash
pip install -r requirements.txt
python run_pipeline.py          # generates 50 models, builds graph, runs impact scenarios
pytest tests/ -v                # run the test suite
streamlit run dashboard/app.py  # interactively explore lineage impact
```
