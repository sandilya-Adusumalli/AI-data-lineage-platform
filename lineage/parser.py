"""
parser.py
Walks the models/ directory, extracts each model's `{{ ref('x') }}`
dependencies via regex (no full SQL parser needed for this — dbt's own
ref() convention is the lineage contract), and builds a directed graph
where an edge A -> B means "B depends on A" (A is upstream of B).

Also loads dashboards.yml and adds each dashboard as a terminal node
depending on the mart models it queries, so impact analysis can answer
"which dashboards break if I change this model?"
"""
import re
from pathlib import Path

import networkx as nx
import yaml

MODELS_DIR = Path(__file__).resolve().parents[1] / "models"
REF_PATTERN = re.compile(r"ref\('([a-zA-Z0-9_]+)'\)")


def build_lineage_graph() -> nx.DiGraph:
    graph = nx.DiGraph()

    sql_files = list(MODELS_DIR.glob("**/*.sql"))
    for sql_file in sql_files:
        model_name = sql_file.stem
        graph.add_node(model_name, kind="model", layer=sql_file.parent.name)
        content = sql_file.read_text()
        upstream_refs = set(REF_PATTERN.findall(content))
        for upstream in upstream_refs:
            graph.add_edge(upstream, model_name)

    dashboards_path = MODELS_DIR / "dashboards.yml"
    if dashboards_path.exists():
        dashboards = yaml.safe_load(dashboards_path.read_text())
        for dashboard_name, marts in dashboards.items():
            graph.add_node(dashboard_name, kind="dashboard", layer="dashboard")
            for mart in marts:
                graph.add_edge(mart, dashboard_name)

    return graph
