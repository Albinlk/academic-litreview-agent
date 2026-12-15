from pathlib import Path
from uuid import UUID

from fastapi import BackgroundTasks, FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware

from backend.database import DatabaseError, DatabaseUnavailableError, run_migration_file
from backend.models import (
    ResultsResponse,
    RunRequest,
    RunStatus,
    ScorePaperRequest,
    ScorePaperResponse,
    SearchAcademicRequest,
    SearchAcademicResponse,
    SummaryPaperRequest,
    SummaryPaperResponse,
)
from backend.services.results import list_results
from backend.services.runs import create_run, get_run, process_run
from backend.services.score import score_paper
from backend.services.search import save_papers, search_provider
from backend.services.summarize import summarize_paper


def create_app() -> FastAPI:
    app = FastAPI(title="AcademicResearchAgent API", version="0.1.0")
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.get("/health")
    def health():
        return {"status": "ok"}

    @app.post("/admin/migrate")
    def migrate():
        migration = Path(__file__).parent / "migrations" / "001_create_tables.sql"
        try:
            run_migration_file(str(migration))
        except (DatabaseError, DatabaseUnavailableError) as exc:
            raise _database_unavailable(exc) from exc
        return {"status": "ok"}

    @app.post("/search_academic", response_model=SearchAcademicResponse)
    async def search_academic(payload: SearchAcademicRequest):
        try:
            papers = save_papers(await search_provider(payload.topic, payload.max_results))
        except (DatabaseError, DatabaseUnavailableError) as exc:
            raise _database_unavailable(exc) from exc
        return SearchAcademicResponse(
            status="ok",
            paper_ids=[paper.id for paper in papers],
            papers=papers,
        )

    @app.post("/score_paper", response_model=ScorePaperResponse)
    async def score(payload: ScorePaperRequest):
        try:
            scores = await score_paper(payload.paper_id, payload.topic)
        except ValueError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        except (DatabaseError, DatabaseUnavailableError) as exc:
            raise _database_unavailable(exc) from exc
        return ScorePaperResponse(status="ok", scores=scores)

    @app.post("/summarize_paper", response_model=SummaryPaperResponse)
    async def summarize(payload: SummaryPaperRequest):
        try:
            result = await summarize_paper(
                payload.paper_id,
                payload.topic,
                payload.text,
                payload.use_abstract_only,
            )
        except ValueError as exc:
            raise HTTPException(status_code=404, detail=str(exc)) from exc
        except (DatabaseError, DatabaseUnavailableError) as exc:
            raise _database_unavailable(exc) from exc
        return SummaryPaperResponse(status="ok", **result)

    @app.get("/results", response_model=ResultsResponse)
    def results(
        page: int = Query(default=0, ge=0),
        size: int = Query(default=20, ge=1, le=100),
    ):
        try:
            return ResultsResponse(papers=list_results(page, size))
        except (DatabaseError, DatabaseUnavailableError) as exc:
            raise _database_unavailable(exc) from exc

    @app.post("/runs", response_model=RunStatus)
    async def start_run(payload: RunRequest, background_tasks: BackgroundTasks):
        try:
            run = create_run(payload.topic)
        except (DatabaseError, DatabaseUnavailableError) as exc:
            raise _database_unavailable(exc) from exc
        background_tasks.add_task(process_run, run.id, payload.topic, payload.max_results)
        return run

    @app.get("/runs/{run_id}", response_model=RunStatus)
    def run_status(run_id: UUID):
        try:
            run = get_run(run_id)
        except (DatabaseError, DatabaseUnavailableError) as exc:
            raise _database_unavailable(exc) from exc
        if not run:
            raise HTTPException(status_code=404, detail="Run not found")
        return run

    return app


def _database_unavailable(exc: Exception) -> HTTPException:
    return HTTPException(
        status_code=503,
        detail=(
            "Database unavailable. Start PostgreSQL, create the "
            "academic_research_agent database, set DATABASE_URL if needed, "
            "then run POST /admin/migrate."
        ),
    )


app = create_app()
