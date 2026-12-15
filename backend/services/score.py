import json
import os
from typing import Any
from uuid import UUID

import httpx

from backend.database import fetch_one
from backend.services.search import get_paper


OLLAMA_URL = os.getenv("OLLAMA_URL", "http://localhost:11434/api/generate")
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "llama3.1")


async def score_paper(paper_id: UUID, topic: str) -> dict[str, Any]:
    paper = get_paper(paper_id)
    if not paper:
        raise ValueError("Paper not found")

    summary = fetch_one(
        "SELECT summary, problem, method, result, limitation FROM summaries WHERE paper_id = %s",
        (str(paper_id),),
    )
    scores = await _score_with_llm(paper, summary, topic)
    return upsert_score(paper_id, scores)


def upsert_score(paper_id: UUID, scores: dict[str, Any]) -> dict[str, Any]:
    row = fetch_one(
        """
        INSERT INTO paper_scores (paper_id, relevance, novelty, venue_score, notes)
        VALUES (%s, %s, %s, %s, %s)
        ON CONFLICT (paper_id)
        DO UPDATE SET
          relevance = EXCLUDED.relevance,
          novelty = EXCLUDED.novelty,
          venue_score = EXCLUDED.venue_score,
          notes = EXCLUDED.notes
        RETURNING relevance, novelty, venue_score, notes
        """,
        (
            str(paper_id),
            scores["relevance"],
            scores["novelty"],
            scores["venue_score"],
            scores.get("notes"),
        ),
    )
    return row or scores


async def _score_with_llm(
    paper: dict[str, Any], summary: dict[str, Any] | None, topic: str
) -> dict[str, Any]:
    prompt = f"""
Rate this paper for a literature review on "{topic}".
Return only JSON with keys relevance, novelty, venue_score, notes.
relevance and novelty are 0-10. venue_score is 0-2.

Title: {paper.get("title")}
Venue: {paper.get("venue")}
Year: {paper.get("year")}
Abstract: {paper.get("abstract")}
Existing summary: {summary}
"""
    try:
        async with httpx.AsyncClient(timeout=20) as client:
            response = await client.post(
                OLLAMA_URL,
                json={"model": OLLAMA_MODEL, "prompt": prompt, "stream": False},
            )
            response.raise_for_status()
            text = response.json().get("response", "{}")
            parsed = json.loads(_extract_json(text))
            return _clean_scores(parsed)
    except Exception:
        return _stub_score(paper, topic)


def _stub_score(paper: dict[str, Any], topic: str) -> dict[str, Any]:
    haystack = f"{paper.get('title', '')} {paper.get('abstract', '')}".lower()
    topic_terms = [term for term in topic.lower().split() if len(term) > 3]
    overlap = sum(1 for term in topic_terms if term in haystack)
    relevance = min(10.0, 6.5 + overlap)
    novelty = 6.8 if (paper.get("year") or 0) >= 2022 else 5.9
    venue = (paper.get("venue") or "").lower()
    venue_score = 2.0 if any(marker in venue for marker in ["acm", "ieee", "springer"]) else 1.0
    return {
        "relevance": relevance,
        "novelty": novelty,
        "venue_score": venue_score,
        "notes": "Deterministic fallback score generated because the LLM was unavailable.",
    }


def _clean_scores(value: dict[str, Any]) -> dict[str, Any]:
    return {
        "relevance": max(0.0, min(10.0, float(value.get("relevance", 0)))),
        "novelty": max(0.0, min(10.0, float(value.get("novelty", 0)))),
        "venue_score": max(0.0, min(2.0, float(value.get("venue_score", 0)))),
        "notes": value.get("notes"),
    }


def _extract_json(text: str) -> str:
    start = text.find("{")
    end = text.rfind("}")
    if start == -1 or end == -1:
        return "{}"
    return text[start : end + 1]
