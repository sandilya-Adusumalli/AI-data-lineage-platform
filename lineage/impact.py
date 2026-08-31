"""
impact.py
Given a model name, computes everything downstream of it (all models
and dashboards that would be affected by a breaking change), plus a
simple HIGH/MEDIUM/LOW risk rating based on how far the blast radius
reaches.
"""
import networkx as nx


def analyze_impact(graph: nx.DiGraph, model_name: str) -> dict:
    if model_name not in graph:
        return {"error": f"Model '{model_name}' not found in lineage graph."}

    descendants = nx.descendants(graph, model_name)
    affected_models = sorted(
        n for n in descendants if graph.nodes[n].get("kind") == "model"
    )
    affected_dashboards = sorted(
        n for n in descendants if graph.nodes[n].get("kind") == "dashboard"
    )

    if affected_dashboards:
        risk = "HIGH"
    elif len(affected_models) > 5:
        risk = "MEDIUM"
    elif affected_models:
        risk = "LOW"
    else:
        risk = "NONE"

    return {
        "changed_model": model_name,
        "affected_model_count": len(affected_models),
        "affected_models": affected_models,
        "affected_dashboards": affected_dashboards,
        "risk": risk,
    }


def find_upstream(graph: nx.DiGraph, model_name: str) -> list:
    if model_name not in graph:
        return []
    return sorted(nx.ancestors(graph, model_name))
