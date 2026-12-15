from uuid import UUID

from pydantic import BaseModel, Field


class RunRequest(BaseModel):
    topic: str = Field(min_length=2)
    max_results: int = Field(default=50, ge=1, le=100)


class RunStatus(BaseModel):
    id: UUID
    topic: str
    status: str
    stage: str
    progress: int
    message: str | None = None
    paper_ids: list[UUID] = []
    error: str | None = None
