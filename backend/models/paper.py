from uuid import UUID

from pydantic import BaseModel, Field


class Paper(BaseModel):
    id: UUID
    title: str
    abstract: str | None = None
    year: int | None = None
    venue: str | None = None
    doi: str | None = None
    pdf_url: str | None = None
    source: str | None = None
    topic: str | None = None


class SearchAcademicRequest(BaseModel):
    topic: str = Field(min_length=2)
    max_results: int = Field(default=50, ge=1, le=100)


class SearchAcademicResponse(BaseModel):
    status: str
    paper_ids: list[UUID]
    papers: list[Paper]
