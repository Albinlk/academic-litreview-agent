from uuid import UUID

from pydantic import BaseModel, Field


class ScorePaperRequest(BaseModel):
    paper_id: UUID
    topic: str = Field(min_length=2)


class ScoreResult(BaseModel):
    relevance: float
    novelty: float
    venue_score: float
    notes: str | None = None


class ScorePaperResponse(BaseModel):
    status: str
    scores: ScoreResult
