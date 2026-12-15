from uuid import UUID

from pydantic import BaseModel


class ResultsPaper(BaseModel):
    id: UUID
    title: str
    year: int | None = None
    venue: str | None = None
    relevance: float | None = None
    novelty: float | None = None
    venue_score: float | None = None
    summary: str | None = None
    problem: str | None = None
    method: str | None = None
    result: str | None = None
    limitation: str | None = None


class ResultsResponse(BaseModel):
    papers: list[ResultsPaper]
