# Contributing

Thanks for your interest in improving this project. Bug reports, fixes, and
small focused features are welcome.

## Local setup

Prerequisites: Python 3.11+, PostgreSQL 14+, Flutter (Dart 3), optionally [Ollama](https://ollama.com).

### Backend

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate    macOS/Linux: source .venv/bin/activate
pip install -r backend/requirements.txt
cp backend/.env.example backend/.env   # then edit DATABASE_URL etc.
python -m uvicorn backend.main:app --reload
curl -X POST http://localhost:8000/admin/migrate
```

Run commands from the repository root (the backend is imported as the `backend` package).

### Mobile

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

Use `http://10.0.2.2:8000` for the Android emulator, or your machine's LAN IP for a physical device.

## Checks before opening a PR

```bash
# backend (from repo root; tests run offline, no database needed)
python -m unittest discover -s backend/tests -t .

# mobile
cd mobile
flutter analyze
flutter test
```

## Pull request flow

1. Open an issue first for anything larger than a small fix.
2. Fork the repo and create a branch from `main` (e.g. `fix/results-paging`).
3. Keep changes focused; add or update tests where it makes sense.
4. Make sure the checks above pass.
5. Open a PR using the template and describe what changed and how you tested it.

## Code style

- Python: PEP 8, type hints, keep FastAPI routes thin and logic in `backend/services/`.
- Dart: follow `flutter_lints` (`mobile/analysis_options.yaml`); run `dart format .`.
- Do not change API contracts (`backend/models/`, `mobile/lib/services/api_service.dart`) without updating both sides.
- Never commit secrets. Configuration goes in `backend/.env` (git-ignored); document new variables in `backend/.env.example`.

By contributing you agree that your contributions are licensed under the [MIT License](LICENSE).
Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).
