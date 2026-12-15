import hashlib
import os
from typing import Any
from uuid import UUID

import httpx

from backend.database import fetch_all, fetch_one
from backend.models.paper import Paper


SEMANTIC_SCHOLAR_URL = "https://api.semanticscholar.org/graph/v1/paper/search"


async def search_provider(topic: str, max_results: int) -> list[dict[str, Any]]:
    params = {
        "query": topic,
        "limit": max_results,
        "fields": "title,abstract,year,venue,externalIds,openAccessPdf,url",
    }
    headers = {}
    if api_key := os.getenv("SEMANTIC_SCHOLAR_API_KEY"):
        headers["x-api-key"] = api_key

    try:
        async with httpx.AsyncClient(timeout=15) as client:
            response = await client.get(SEMANTIC_SCHOLAR_URL, params=params, headers=headers)
            response.raise_for_status()
            data = response.json().get("data", [])
            if data:
                return [_normalize_semantic_scholar(item, topic) for item in data]
    except Exception:
        pass

    return _stub_papers(topic, max_results)


def save_papers(papers: list[dict[str, Any]]) -> list[Paper]:
    saved: list[Paper] = []
    for paper in papers:
        doi = paper.get("doi")
        if doi:
            row = fetch_one(
                """
                INSERT INTO papers (title, abstract, year, venue, doi, pdf_url, source, topic)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                ON CONFLICT (doi) WHERE doi IS NOT NULL AND doi <> ''
                DO UPDATE SET
                  title = EXCLUDED.title,
                  abstract = EXCLUDED.abstract,
                  year = EXCLUDED.year,
                  venue = EXCLUDED.venue,
                  pdf_url = EXCLUDED.pdf_url,
                  source = EXCLUDED.source,
                  topic = EXCLUDED.topic
                RETURNING id, title, abstract, year, venue, doi, pdf_url, source, topic
                """,
                (
                    paper["title"],
                    paper.get("abstract"),
                    paper.get("year"),
                    paper.get("venue"),
                    doi,
                    paper.get("pdf_url"),
                    paper.get("source"),
                    paper.get("topic"),
                ),
            )
        else:
            row = fetch_one(
                """
                INSERT INTO papers (title, abstract, year, venue, doi, pdf_url, source, topic)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                RETURNING id, title, abstract, year, venue, doi, pdf_url, source, topic
                """,
                (
                    paper["title"],
                    paper.get("abstract"),
                    paper.get("year"),
                    paper.get("venue"),
                    None,
                    paper.get("pdf_url"),
                    paper.get("source"),
                    paper.get("topic"),
                ),
            )
        if row:
            saved.append(Paper(**row))
    return saved


def get_paper(paper_id: UUID) -> dict[str, Any] | None:
    return fetch_one(
        """
        SELECT id, title, abstract, year, venue, doi, pdf_url, source, topic
        FROM papers
        WHERE id = %s
        """,
        (str(paper_id),),
    )


def list_papers_by_ids(paper_ids: list[UUID]) -> list[Paper]:
    if not paper_ids:
        return []
    rows = fetch_all(
        """
        SELECT id, title, abstract, year, venue, doi, pdf_url, source, topic
        FROM papers
        WHERE id = ANY(%s::uuid[])
        """,
        ([str(pid) for pid in paper_ids],),
    )
    return [Paper(**row) for row in rows]


def _normalize_semantic_scholar(item: dict[str, Any], topic: str) -> dict[str, Any]:
    external_ids = item.get("externalIds") or {}
    pdf = item.get("openAccessPdf") or {}
    return {
        "title": item.get("title") or "Untitled paper",
        "abstract": item.get("abstract"),
        "year": item.get("year"),
        "venue": item.get("venue"),
        "doi": external_ids.get("DOI"),
        "pdf_url": pdf.get("url") or item.get("url"),
        "source": "semantic_scholar",
        "topic": topic,
    }


def _stub_papers(topic: str, max_results: int) -> list[dict[str, Any]]:
    count = min(max_results, 5)
    seed = int(hashlib.sha256(topic.encode("utf-8")).hexdigest()[:8], 16)
    venues = ["ACM Computing Surveys", "IEEE Access", "arXiv", "Information Systems Frontiers", "Expert Systems"]
    return [
        {
            "title": f"{topic.title()}: Evidence and Open Challenges #{index + 1}",
            "abstract": (
                f"This deterministic stub paper reviews methods, datasets, and limitations "
                f"for {topic}. It is generated when the academic search provider is unavailable."
            ),
            "year": 2020 + ((seed + index) % 5),
            "venue": venues[index % len(venues)],
            "doi": f"10.0000/academic-agent.{seed}.{index}",
            "pdf_url": None,
            "source": "stub",
            "topic": topic,
        }
        for index in range(count)
    ]
