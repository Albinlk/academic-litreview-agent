# API Schema Notes

The backend exposes stable DTOs for the Flutter client:

- `POST /search_academic`
- `POST /score_paper`
- `POST /summarize_paper`
- `GET /results`
- `POST /runs`
- `GET /runs/{run_id}`

Future Stitch UI syncs should not change these API contracts unless explicitly requested.
