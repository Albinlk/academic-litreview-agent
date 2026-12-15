from uuid import UUID

from backend.database import fetch_one
from backend.models.run import RunStatus
from backend.services.score import score_paper
from backend.services.search import save_papers, search_provider
from backend.services.summarize import summarize_paper


def create_run(topic: str) -> RunStatus:
    row = fetch_one(
        """
        INSERT INTO research_runs (topic, status, stage, progress, message)
        VALUES (%s, 'queued', 'queued', 0, 'Queued literature review run')
        RETURNING id, topic, status, stage, progress, message, paper_ids, error
        """,
        (topic,),
    )
    return _run_status(row)


def get_run(run_id: UUID) -> RunStatus | None:
    row = fetch_one(
        """
        SELECT id, topic, status, stage, progress, message, paper_ids, error
        FROM research_runs
        WHERE id = %s
        """,
        (str(run_id),),
    )
    return _run_status(row) if row else None


async def process_run(run_id: UUID, topic: str, max_results: int) -> None:
    try:
        _update_run(run_id, "running", "searching", 10, "Crawling web and databases...")
        raw_papers = await search_provider(topic, max_results)
        papers = save_papers(raw_papers)
        paper_ids = [paper.id for paper in papers]
        _update_run(
            run_id,
            "running",
            "scoring",
            35,
            "Filtering and scoring papers...",
            paper_ids,
        )

        total = max(len(papers), 1)
        for index, paper in enumerate(papers):
            await score_paper(paper.id, topic)
            progress = 35 + int(((index + 1) / total) * 25)
            _update_run(run_id, "running", "scoring", progress, "Filtering and scoring papers...", paper_ids)

        _update_run(run_id, "running", "summarizing", 65, "Generating summaries...", paper_ids)
        for index, paper in enumerate(papers):
            await summarize_paper(paper.id, topic, paper.abstract, True)
            progress = 65 + int(((index + 1) / total) * 25)
            _update_run(run_id, "running", "summarizing", progress, "Generating summaries...", paper_ids)

        _update_run(
            run_id,
            "done",
            "draft_ready",
            100,
            "Writing draft literature-review section...",
            paper_ids,
        )
    except Exception as exc:
        _update_run(run_id, "error", "failed", 100, "Run failed", error=str(exc))


def _update_run(
    run_id: UUID,
    status: str,
    stage: str,
    progress: int,
    message: str,
    paper_ids: list[UUID] | None = None,
    error: str | None = None,
) -> None:
    fetch_one(
        """
        UPDATE research_runs
        SET status = %s,
            stage = %s,
            progress = %s,
            message = %s,
            paper_ids = COALESCE(%s::uuid[], paper_ids),
            error = %s,
            updated_at = NOW()
        WHERE id = %s
        RETURNING id
        """,
        (
            status,
            stage,
            progress,
            message,
            [str(pid) for pid in paper_ids] if paper_ids is not None else None,
            error,
            str(run_id),
        ),
    )


def _run_status(row) -> RunStatus:
    return RunStatus(
        id=row["id"],
        topic=row["topic"],
        status=row["status"],
        stage=row["stage"],
        progress=row["progress"],
        message=row.get("message"),
        paper_ids=row.get("paper_ids") or [],
        error=row.get("error"),
    )
