# TaskFlow

An asynchronous task-processing service: submit a text task over a REST API, a
background worker sends it to an LLM, and a React dashboard tracks the state
until the result is ready.

**Status: work in progress.** See the [Roadmap](#roadmap) for what is built and
what is not. Every checked item below is runnable from a clean clone with
`make install && make dev`.

---

## Why this project

The interesting problem is not "call an LLM". It is that an LLM call takes
seconds while an HTTP request should answer in milliseconds. That mismatch is
what forces the whole architecture: the API accepts the work and returns
immediately, a queue holds it, a separate worker process does the slow part,
and the client discovers the outcome afterwards. Everything else here —
Postgres, Redis, the polling dashboard — follows from that one constraint.

## Architecture

```
                  ┌──────────────┐
                  │  React + TS  │  polls GET /tasks/{id}
                  │    (Vite)    │
                  └──────┬───────┘
                         │ HTTP (CORS)
                  ┌──────▼───────┐
                  │   FastAPI    │  POST /tasks → 202 Accepted
                  │              │
                  └──┬────────┬──┘
                     │        │
          enqueue ┌──▼──┐  ┌──▼───────┐
                  │Redis│  │ Postgres │  task rows: status, input, result
                  └──┬──┘  └──▲───────┘
                     │        │
                  ┌──▼────────┴──┐
                  │Celery worker │ → LLM provider
                  └──────────────┘
```

Request flow:

1. `POST /tasks` validates the payload, persists the task as `QUEUED`, pushes a
   job onto Redis and returns **202 Accepted** with the task id. It does *not*
   wait for the work.
2. The Celery worker picks the job up, moves the task to `STARTED`, calls the
   LLM, and writes `DONE` or `FAILED` with the result.
3. The dashboard polls `GET /tasks/{id}` and re-renders on each state change.

## Design decisions

| Decision | Why | What was rejected |
| --- | --- | --- |
| `202 Accepted`, not `201 Created` | The resource that matters (the result) does not exist yet; the client must come back for it. `201` would imply the work is done. | Blocking the request until the LLM answers — ties up a connection for seconds and times out behind most proxies. |
| Celery + Redis | Redis is both broker and result backend, so one dependency covers both at this scale. The producer/consumer split is the point, not the broker brand. | RabbitMQ (more operational surface than this needs); FastAPI `BackgroundTasks` (dies with the process, no retries, no visibility). |
| Status polling | Trivially debuggable, survives reconnects, works through every proxy. | WebSockets — better UX, but adds connection-state handling for a dashboard that updates every few seconds. |
| Explicit CORS origins | `allow_origins=["*"]` works and hides a real decision. The allowed origin is configuration, so it lives in the environment. | Wildcard origins. |
| SQLModel | One set of type definitions serving both the ORM and the API schema, so the database model and the response model cannot silently diverge. | SQLAlchemy + separate Pydantic models (more code for no gain here). |

## Tech stack

**Backend** — Python 3.12, FastAPI, Pydantic/SQLModel, Celery, Redis, Postgres,
pytest, ruff.
**Frontend** — React 19, TypeScript, Vite, ESLint.
**Infrastructure** — Docker Compose, GitHub Actions.

## Prerequisites

| Tool | Version | Check |
| --- | --- | --- |
| Python | ≥ 3.12 | `python3 --version` |
| Node.js | ≥ 18 | `node --version` |
| Docker + Compose v2 | any recent | `docker compose version` |

## Quickstart

```bash
git clone <repo-url> && cd taskflow
cp backend/.env.example backend/.env
cp frontend/.env.example frontend/.env.local
make install
make dev
```

- API: <http://127.0.0.1:8000> — interactive docs at `/docs`
- Web: <http://localhost:5173>

Verify the two halves are actually talking: the dashboard shows the API status
it read over HTTP. Stop the API with Ctrl-C and reload the page — it must render
an error state, not hang.

## Commands

Run `make` with no arguments for the current list.

| Command | What it does |
| --- | --- |
| `make install` | Install backend and frontend dependencies |
| `make dev` | Run API and web dev server together |
| `make api` / `make web` | Run one side only |
| `make lint` | ruff on the backend, eslint on the frontend |
| `make format` | Auto-format the backend |
| `make typecheck` | `tsc --noEmit` on the frontend |
| `make test` | Backend and frontend test suites |
| `make check` | Everything CI runs |
| `make clean` | Remove virtualenv, node_modules, caches |

## Project layout

```
taskflow/
├── backend/
│   ├── app/
│   │   ├── main.py          # app factory, middleware, router wiring
│   │   ├── config.py        # environment-backed settings
│   │   ├── api/             # routers — HTTP concerns only
│   │   ├── services/        # business logic, no HTTP or SQL imports
│   │   ├── repositories/    # database access
│   │   ├── models/          # SQLModel entities and API schemas
│   │   └── worker/          # Celery app and task definitions
│   ├── tests/
│   ├── requirements.txt
│   └── requirements-dev.txt
├── frontend/
│   └── src/
│       ├── api/             # typed client for the backend
│       ├── components/      # TaskForm, TaskList, TaskItem
│       ├── hooks/           # useTasks, polling logic
│       └── types.ts         # types mirroring the API contract
├── docker-compose.yml
├── Makefile
└── README.md
```

The layering rule is one-directional: `api → services → repositories`. A router
never touches the database and a service never imports FastAPI. That is what
makes the business logic testable without spinning up an HTTP server.

## Configuration

No secret is ever committed. Both `.env.example` files are checked in with
placeholder values; the real files are gitignored.

**`backend/.env`**

| Variable | Example | Purpose |
| --- | --- | --- |
| `DATABASE_URL` | `postgresql://user:pass@localhost:5432/taskflow` | Postgres connection |
| `REDIS_URL` | `redis://localhost:6379/0` | Celery broker and result backend |
| `ALLOWED_ORIGINS` | `http://localhost:5173` | Comma-separated CORS origins |
| `LLM_PROVIDER` | `mock` | `mock` needs no key or network |
| `LLM_API_KEY` | — | Only required when `LLM_PROVIDER` is a real provider |

**`frontend/.env.local`**

| Variable | Example | Purpose |
| --- | --- | --- |
| `VITE_API_URL` | `http://127.0.0.1:8000` | API base URL |

Vite only exposes variables prefixed `VITE_`, and everything it exposes is
compiled into the public bundle. Nothing secret can live in the frontend.

## API

| Method | Path | Response | Notes |
| --- | --- | --- | --- |
| `GET` | `/health` | `200` | Liveness check |
| `POST` | `/tasks` | `202` | Returns the task id; work happens out of band |
| `GET` | `/tasks/{id}` | `200` / `404` | Current status and result if finished |
| `GET` | `/tasks` | `200` | List, newest first |

`status` is one of `QUEUED`, `STARTED`, `DONE`, `FAILED`.

Full schema, with request and response examples, is generated from the type
annotations and served at `/docs`.

## Testing

```bash
make test          # both suites
make test-backend  # pytest only
```

Backend tests use FastAPI's `TestClient` against an in-memory database, so the
suite needs no running Postgres or Redis. The LLM is exercised through the
`mock` provider — tests never make a network call.

## Roadmap

- [ ] **Phase 0** — Skeletons: FastAPI `/health`, React+Vite+TS, CORS wired
- [ ] **Phase 1** — REST API, in-memory storage, `202` semantics
- [ ] **Phase 2** — React dashboard: create tasks, poll status
- [ ] **Phase 3** — Celery + Redis: real `QUEUED → STARTED → DONE` transitions
- [ ] **Phase 4** — LLM layer: mock provider first, then a real one
- [ ] **Phase 5** — Postgres, Docker Compose, public deployment

## Notes

Written as a learning project, so decisions are documented even where they are
obvious to someone who has built this before. `docs/notes.md` records what each
phase taught me, including the things that broke.

## License

MIT