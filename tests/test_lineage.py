import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from lineage.parser import build_lineage_graph
from lineage.impact import analyze_impact, find_upstream


def test_graph_contains_all_50_models_and_5_dashboards():
    graph = build_lineage_graph()
    models = [n for n, d in graph.nodes(data=True) if d.get("kind") == "model"]
    dashboards = [n for n, d in graph.nodes(data=True) if d.get("kind") == "dashboard"]
    assert len(models) == 50
    assert len(dashboards) == 5


def test_raw_model_change_has_wide_blast_radius():
    graph = build_lineage_graph()
    impact = analyze_impact(graph, "raw_customers")
    # A raw source feeding staging/intermediate/marts should affect many models
    assert impact["affected_model_count"] > 10
    assert impact["risk"] == "HIGH"


def test_unknown_model_returns_error_not_crash():
    graph = build_lineage_graph()
    impact = analyze_impact(graph, "this_model_does_not_exist")
    assert "error" in impact


def test_upstream_and_downstream_are_consistent():
    graph = build_lineage_graph()
    # For any model B that appears downstream of A, A must appear upstream of B
    impact = analyze_impact(graph, "raw_customers")
    for affected in impact["affected_models"][:5]:
        upstream_of_affected = find_upstream(graph, affected)
        assert "raw_customers" in upstream_of_affected
