from backend.database import fetch_all
from backend.models.results import ResultsPaper


def list_results(page: int = 0, size: int = 20) -> list[ResultsPaper]:
    offset = max(page, 0) * max(size, 1)
    rows = fetch_all(
        """
        SELECT
          p.id,
          p.title,
          p.year,
          p.venue,
          ps.relevance,
          ps.novelty,
          ps.venue_score,
          s.summary,
          s.problem,
          s.method,
          s.result,
          s.limitation
        FROM papers p
        JOIN paper_scores ps ON ps.paper_id = p.id
        LEFT JOIN summaries s ON s.paper_id = p.id
        WHERE ps.relevance >= 7
        ORDER BY ps.relevance DESC, ps.novelty DESC, p.year DESC NULLS LAST
        LIMIT %s OFFSET %s
        """,
        (size, offset),
    )
    return [ResultsPaper(**row) for row in rows]
