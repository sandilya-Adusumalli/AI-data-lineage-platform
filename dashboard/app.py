"""
app.py
Interactive lineage explorer: pick a model, see what breaks downstream.
Run with: streamlit run dashboard/app.py
"""
import sys
from pathlib import Path

import streamlit as st

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from lineage.parser import build_lineage_graph
from lineage.impact import analyze_impact, find_upstream
from ai.explain import explain

st.set_page_config(page_title="Data Lineage & Impact Analysis", layout="wide")
st.title("🕸️ AI Data Lineage & Impact Analysis Platform")

graph = build_lineage_graph()
model_nodes = sorted(n for n, d in graph.nodes(data=True) if d.get("kind") == "model")

c1, c2 = st.columns(2)
c1.metric("Models mapped", len(model_nodes))
c2.metric("Total dependency edges", graph.number_of_edges())

selected = st.selectbox("Select a model to analyze", model_nodes)

if selected:
    impact = analyze_impact(graph, selected)
    upstream = find_upstream(graph, selected)

    risk_color = {"HIGH": "🔴", "MEDIUM": "🟡", "LOW": "🟢", "NONE": "⚪"}
    st.subheader(f"{risk_color.get(impact['risk'], '')} Impact of changing `{selected}` — Risk: {impact['risk']}")

    col1, col2 = st.columns(2)
    with col1:
        st.markdown(f"**Upstream dependencies ({len(upstream)})**")
        st.write(upstream if upstream else "None (source model)")
    with col2:
        st.markdown(f"**Downstream models affected ({impact['affected_model_count']})**")
        st.write(impact["affected_models"] if impact["affected_models"] else "None")

    if impact["affected_dashboards"]:
        st.warning(f"⚠️ Affects dashboards: {', '.join(impact['affected_dashboards'])}")

    st.subheader("AI Summary")
    st.code(explain(impact), language=None)
