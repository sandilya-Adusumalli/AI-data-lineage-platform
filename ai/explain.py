"""
explain.py
Turns a structured impact-analysis result into a short, readable
summary for a data engineer about to make a schema change.
"""
import os


def _rule_based(impact: dict) -> str:
    if impact.get("error"):
        return impact["error"]
    lines = [
        f"DOWNSTREAM IMPACT for `{impact['changed_model']}`:",
        f"  {impact['affected_model_count']} downstream model(s)",
        f"  {len(impact['affected_dashboards'])} dashboard(s)",
        f"  Risk: {impact['risk']}",
    ]
    if impact["affected_dashboards"]:
        lines.append(f"\nAffected dashboards: {', '.join(impact['affected_dashboards'])}")
    if impact["risk"] in ("HIGH", "MEDIUM"):
        lines.append(
            "\nRecommended action: coordinate this change with the owners of the "
            "affected dashboards/models before deploying, and add a backward-compatible "
            "column/view if possible instead of a breaking rename."
        )
    else:
        lines.append("\nThis change appears low-risk with the current lineage graph.")
    return "\n".join(lines)


def _llm_based(impact: dict) -> str:
    import anthropic

    client = anthropic.Anthropic()
    prompt = f"""You are a data platform engineer. Given this structured
downstream-impact analysis for a proposed schema change, write a short
(under 100 words) risk summary and recommendation for the engineer
making the change.

DATA:
{impact}
"""
    msg = client.messages.create(model="claude-sonnet-4-6", max_tokens=300,
                                  messages=[{"role": "user", "content": prompt}])
    return msg.content[0].text


def explain(impact: dict) -> str:
    if os.environ.get("ANTHROPIC_API_KEY"):
        try:
            return _llm_based(impact)
        except Exception:
            return _rule_based(impact)
    return _rule_based(impact)
