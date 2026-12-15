# AcademicResearchAgent

[![CI](https://github.com/Albinlk/academic-litreview-agent/actions/workflows/ci.yml/badge.svg)](https://github.com/Albinlk/academic-litreview-agent/actions/workflows/ci.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A Flutter + FastAPI agent that searches academic papers for a topic, scores and summarizes them, and drafts a literature-review section.

A user enters a research topic in the Flutter mobile app; the FastAPI backend searches Semantic Scholar, stores papers in PostgreSQL, scores and summarizes them with a local LLM (Ollama) or deterministic fallbacks, and the app displays high-relevance results with a shareable Markdown draft.

## Features

- Topic-driven literature search via the Semantic Scholar API (deterministic stub data when offline).
- Relevance, novelty, and venue scoring per paper (LLM or rule-based fallback).
- Structured summaries: problem, method, result, limitation.
- Background review runs with progress polling from the app.
- Markdown literature-review draft shared through the platform share sheet.
- Runs fully offline for development: Semantic Scholar and Ollama are optional.

## Architecture

```text
Flutter app (mobile/)  --HTTP/JSON-->  FastAPI (backend/main.py)
  Riverpod + http                        |-- services/search.py     -> Semantic Scholar API (optional)
  API_BASE_URL (--dart-define)           |-- services/score.py      -> Ollama /api/generate (optional)
                                         |-- services/summarize.py  -> Ollama /api/generate (optional)
                                         |-- services/runs.py       background workflow: search -> score -> summarize
                                         `-- database.py            -> PostgreSQL (papers, paper_scores, summaries, research_runs)
```

- `backend/` - FastAPI app, Pydantic models, services, SQL migration.
- `mobile/` - Flutter client; all backend calls live in `lib/services/api_service.dart`.
- `mcp/` - design spec, design tokens, and API contract notes used to generate the Flutter UI layer.

## Quick Start

Prerequisites: Python 3.11+, PostgreSQL 14+, Flutter (Dart 3). Run backend commands from the repository root.

```bash
# 1. Database
createdb academic_research_agent          # or: psql -U postgres -c "CREATE DATABASE academic_research_agent;"

# 2. Backend
python -m venv .venv
source .venv/bin/activate                 # Windows: .venv\Scripts\activate
pip install -r backend/requirements.txt
cp backend/.env.example backend/.env      # edit DATABASE_URL
python -m uvicorn backend.main:app --reload
curl -X POST http://localhost:8000/admin/migrate

# 3. Mobile (new terminal)
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

The app reads the backend URL from the `API_BASE_URL` compile-time define (default `http://localhost:8000`, see `mobile/lib/services/api_service.dart`). Use `http://10.0.2.2:8000` on the Android emulator, or `http://<your-LAN-IP>:8000` on a physical device (start uvicorn with `--host 0.0.0.0` in that case).

## Configuration

The backend reads environment variables, and also loads `backend/.env` if present (via `python-dotenv`; real environment variables take precedence). Copy [`backend/.env.example`](backend/.env.example) to `backend/.env`. Never commit `.env` files.

| Variable | Default | Purpose |
|---|---|---|
| `DATABASE_URL` | `postgresql://postgres@localhost:5432/academic_research_agent` | PostgreSQL connection string |
| `DATABASE_CONNECT_TIMEOUT_SECONDS` | `5` | Connection timeout |
| `OLLAMA_URL` | `http://localhost:11434/api/generate` | Ollama-compatible generate endpoint (optional) |
| `OLLAMA_MODEL` | `llama3.1` | Model used for scoring/summaries |
| `SEMANTIC_SCHOLAR_API_KEY` | _(empty)_ | Optional Semantic Scholar API key |

Mobile: `API_BASE_URL` via `flutter run --dart-define=API_BASE_URL=...`.

## Project Stack

- **Mobile app:** Flutter, Dart 3, Riverpod, `http`, `share_plus`
- **Backend:** Python, FastAPI, Pydantic, `httpx`
- **Database:** PostgreSQL
- **Database driver:** `psycopg2-binary` on Python `<3.14`, `psycopg` on Python `>=3.14`
- **Academic search:** Semantic Scholar API with deterministic fallback data
- **LLM scoring/summarization:** Ollama-compatible HTTP API with deterministic fallback output
- **Design/MCP:** Stitch-style design snapshot in `mcp/`

## Project Layout

```text
.
|-- backend/
|   |-- main.py
|   |-- database.py
|   |-- migrations/
|   |   `-- 001_create_tables.sql
|   |-- models/
|   |-- services/
|   `-- requirements.txt
|-- mobile/
|   |-- android/
|   |-- ios/
|   |-- lib/
|   |   |-- components/
|   |   |-- design/
|   |   |-- models/
|   |   |-- screens/
|   |   `-- services/
|   `-- pubspec.yaml
`-- mcp/
    |-- api_schema/
    |-- components/
    `-- tokens/
```

## Core Features

### Mobile App

- `HomeScreen`: enter a research topic and start a review run.
- `StatusScreen`: polls the backend and displays workflow progress.
- `ResultsScreen`: displays high-relevance papers and expandable summaries.
- Draft generation: assembles a Markdown literature-review draft and opens the platform share sheet.
- Riverpod-powered `ApiService` connects the app to the FastAPI backend.

### Stitch-Named UI Components

The Flutter UI uses the component names from the Stitch-style design spec:

- `TopicInputCard`
- `StatusCard`
- `LoadingCard`
- `PaperListItem`
- `ButtonPrimary`
- `ButtonSecondary`

### Backend API

- `GET /health`: backend health check.
- `POST /admin/migrate`: runs the SQL migration.
- `POST /search_academic`: searches and stores papers.
- `POST /score_paper`: scores a paper for relevance, novelty, and venue strength.
- `POST /summarize_paper`: generates and stores a structured summary.
- `GET /results`: returns papers with relevance score `>= 7`.
- `POST /runs`: starts an end-to-end review workflow.
- `GET /runs/{run_id}`: polls workflow progress.

### Database Tables

- `papers`: paper metadata such as title, abstract, year, venue, DOI, PDF URL, source, and topic.
- `paper_scores`: relevance, novelty, venue score, and notes.
- `summaries`: high-level summary plus problem, method, result, and limitation.
- `research_runs`: workflow status, stage, progress, message, paper IDs, and errors.

## Detailed Setup

### 1. Create the PostgreSQL Database

Create a database named `academic_research_agent`.

```powershell
psql -U postgres
```

```sql
CREATE DATABASE academic_research_agent;
\q
```

### 2. Configure the Backend Database URL

Copy `backend/.env.example` to `backend/.env` and set `DATABASE_URL`, or set it in your shell:

```powershell
$env:DATABASE_URL="postgresql://<user>:<password>@localhost:5432/academic_research_agent"
```

Adjust the username, password, host, or port for your local PostgreSQL setup.

### 3. Install Backend Dependencies

```powershell
python -m venv .venv
.venv\Scripts\activate
python -m pip install -r backend\requirements.txt
```

### 4. Start the Backend

```powershell
python -m uvicorn backend.main:app --reload
```

The backend runs at `http://localhost:8000`. Check health:

```powershell
curl http://localhost:8000/health
```

Expected response:

```json
{"status":"ok"}
```

### 5. Run the Database Migration

With the backend running:

```powershell
curl -X POST http://localhost:8000/admin/migrate
```

You can also use the FastAPI docs at `http://localhost:8000/docs`.

### Troubleshooting Local Runs

If the app shows **Could not reach the research backend**, confirm the backend is running (`curl http://localhost:8000/health`) and that `API_BASE_URL` points at it.

If the backend is reachable but PostgreSQL is not running, the app will show a database setup message. Start PostgreSQL, create the `academic_research_agent` database if needed, set `DATABASE_URL`, then run `POST /admin/migrate`.

For Flutter web, hot restart or restart `flutter run` after changing `API_BASE_URL` or backend configuration.

### 6. Optional: Enable Real LLM Scoring and Summaries

The backend works without Ollama by using fallback scores and summaries. To use a local LLM:

```powershell
ollama serve
ollama pull llama3.1
```

Then set `OLLAMA_URL` / `OLLAMA_MODEL` if they differ from the defaults.

### 7. Optional: Add a Semantic Scholar API Key

The search service works without a key, but a key improves rate limits. Set `SEMANTIC_SCHOLAR_API_KEY` in `backend/.env`.

### 8. Install Flutter Dependencies

```powershell
cd mobile
flutter pub get
```

### 9. Run the Mobile App

```powershell
flutter run --dart-define=API_BASE_URL=http://localhost:8000   # desktop/web
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000    # Android emulator
flutter run --dart-define=API_BASE_URL=http://<your-LAN-IP>:8000  # physical device
```

## App Usage

1. Open the Flutter app.
2. Enter a research topic, for example:

   ```text
   agentic AI for cybersecurity
   ```

3. Tap **Run Literature Review**.
4. Wait while the status screen progresses through:
   - Crawling web and databases
   - Filtering and scoring papers
   - Generating summaries
   - Writing draft literature-review section
5. Review the generated paper cards on the results screen.
6. Expand a paper to view:
   - Problem
   - Method
   - Result
   - Limitation
   - Full summary
7. Tap **Download draft** to share or save a Markdown draft.

## Manual API Tutorial

### Start a Run

```powershell
curl -X POST http://localhost:8000/runs `
  -H "Content-Type: application/json" `
  -d "{\"topic\":\"agentic AI for cybersecurity\",\"max_results\":5}"
```

Copy the returned `id`.

### Poll Run Status

```powershell
curl http://localhost:8000/runs/YOUR_RUN_ID
```

The run is complete when:

```json
{
  "status": "done",
  "stage": "draft_ready",
  "progress": 100
}
```

### List Results

```powershell
curl "http://localhost:8000/results?page=0&size=20"
```

### Search Papers Directly

```powershell
curl -X POST http://localhost:8000/search_academic `
  -H "Content-Type: application/json" `
  -d "{\"topic\":\"agentic AI for cybersecurity\",\"max_results\":5}"
```

### Score a Paper Directly

```powershell
curl -X POST http://localhost:8000/score_paper `
  -H "Content-Type: application/json" `
  -d "{\"paper_id\":\"PAPER_ID\",\"topic\":\"agentic AI for cybersecurity\"}"
```

### Summarize a Paper Directly

```powershell
curl -X POST http://localhost:8000/summarize_paper `
  -H "Content-Type: application/json" `
  -d "{\"paper_id\":\"PAPER_ID\",\"topic\":\"agentic AI for cybersecurity\",\"text\":\"The paper studies X using Y.\",\"use_abstract_only\":true}"
```

## Development Checks

Backend tests (offline, no database needed):

```powershell
python -m unittest discover -s backend/tests -t .
```

Backend syntax check:

```powershell
python -m compileall backend
```

Backend import check:

```powershell
python -c "from backend.main import app; print(app.title)"
```

Flutter analysis:

```powershell
cd mobile
flutter analyze
```

Flutter tests:

```powershell
cd mobile
flutter test
```

## Stitch MCP Workflow

The current design snapshot lives in:

```text
mcp/components/DESIGN.md
mcp/tokens/design_tokens.json
```

When the live Google Stitch MCP server is connected:

1. Sync or export the latest Stitch design.
2. Replace the files in `mcp/components/` and `mcp/tokens/`.
3. Regenerate only the Flutter UI layer:
   - `mobile/lib/design/`
   - `mobile/lib/components/`
   - `mobile/lib/screens/`
4. Keep these stable unless explicitly changing API contracts:
   - `backend/`
   - `mobile/lib/services/api_service.dart`
   - `mobile/lib/models/`

## Notes

- The project can run without Semantic Scholar or Ollama because fallback providers are included.
- PostgreSQL is required for the backend workflow endpoints.
- The live Stitch MCP server was not available during initial generation, so the current UI uses the provided Stitch-style component and token specification.

## Data Sources and Attribution

Paper metadata is provided by the [Semantic Scholar Academic Graph API](https://www.semanticscholar.org/product/api) and is subject to its [API License Agreement](https://www.semanticscholar.org/product/api/license), which requires attribution to Semantic Scholar. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for dependency and service licenses.

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for local setup, checks, and the PR flow, and follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Security

Do not open public issues for vulnerabilities. Report them privately via GitHub Security Advisories ("Report a vulnerability" on the Security tab). See [SECURITY.md](SECURITY.md). The backend has no authentication and is intended for local use.

## License

[MIT](LICENSE) (c) 2026 ALK
