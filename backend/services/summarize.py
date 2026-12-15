import json
from typing import Any
from uuid import UUID

import httpx

from backend.database import fetch_one
from backend.services.score import OLLAMA_MODEL, OLLAMA_URL, _extract_json
from backend.services.search import get_paper


async def summarize_paper(
    paper_id: UUID, topic: str, text: str | None = None, use_abstract_only: bool = True
) -> dict[str, Any]:
    paper = get_paper(paper_id)
    if not paper:
        raise ValueError("Paper not found")
    source_text = paper.get("abstract") if use_abstract_only else text or paper.get("abstract")
    summary = await _summarize_with_llm(paper, topic, source_text or "")
    return upsert_summary(paper_id, summary)


def upsert_summary(paper_id: UUID, summary: dict[str, Any]) -> dict[str, Any]:
    row = fetch_one(
        """
        INSERT INTO summaries (paper_id, summary, problem, method, result, limitation)
        VALUES (%s, %s, %s, %s, %s, %s)
        ON CONFLICT (paper_id)
        DO UPDATE SET
          summary = EXCLUDED.summary,
          problem = EXCLUDED.problem,
          method = EXCLUDED.method,
          result = EXCLUDED.result,
          limitation = EXCLUDED.limitation
        RETURNING summary, problem, method, result, limitation
        """,
        (
            str(paper_id),
            summary["summary"],
            summary["problem"],
            summary["method"],
            summary["result"],
            summary["limitation"],
        ),
    )
    return row or summary


async def _summarize_with_llm(
    paper: dict[str, Any], topic: str, source_text: str
) -> dict[str, str]:
    prompt = f"""
Summarize this academic paper for a literature review on "{topic}".
Return only JSON with keys summary, problem, method, result, limitation.

Title: {paper.get("title")}
Venue: {paper.get("venue")}
Year: {paper.get("year")}
Text: {source_text}
"""
    try:
        async with httpx.AsyncClient(timeout=30) as client:
            response = await client.post(
                OLLAMA_URL,
                json={"model": OLLAMA_MODEL, "prompt": prompt, "stream": False},
            )
            response.raise_for_status()
            parsed = json.loads(_extract_json(response.json().get("response", "{}")))
            return _clean_summary(parsed, paper, topic)
    except Exception:
        return _stub_summary(paper, topic)


def _clean_summary(value: dict[str, Any], paper: dict[str, Any], topic: str) -> dict[str, str]:
    fallback = _stub_summary(paper, topic)
    return {key: str(value.get(key) or fallback[key]) for key in fallback}


def _stub_summary(paper: dict[str, Any], topic: str) -> dict[str, str]:
    title = paper.get("title") or "The paper"
    return {
        "problem": f"{title} studies the need for stronger evidence around {topic}.",
        "method": "It compares methods and literature signals using the available abstract metadata.",
        "result": "The paper appears relevant enough to include in an initial review shortlist.",
        "limitation": "This fallback summary should be replaced with a full-text LLM summary when available.",
        "summary": (
            f"{title} is relevant to {topic} and contributes background evidence for the review. "
            "The current summary is generated from limited metadata. "
            "Use the full paper text for stronger claims before citing it in final writing."
        ),
    }
