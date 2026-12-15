from uuid import UUID

from pydantic import BaseModel, Field


class SummaryPaperRequest(BaseModel):
    paper_id: UUID
    topic: str = Field(min_length=2)
    text: str | None = None
    use_abstract_only: bool = True


class SummaryResult(BaseModel):
    summary: str
    problem: str
    method: str
    result: str
    limitation: str


class SummaryPaperResponse(BaseModel):
    status: str
    summary: str
    problem: str
    method: str
    result: str
    limitation: str
