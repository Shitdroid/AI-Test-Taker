<div align="center">

# GRE / IELTS / TOEFL Practice Platform

**AI-powered standardized test prep** — generate questions, sit timed exams, score essays, and track performance.

[![Next.js](https://img.shields.io/badge/Next.js-16-black?logo=nextdotjs)](https://nextjs.org/)
[![React](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=black)](https://react.dev/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.111-009688?logo=fastapi)](https://fastapi.tiangolo.com/)
[![Python](https://img.shields.io/badge/Python-3.10+-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind-v4-38B2AC?logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![Ollama](https://img.shields.io/badge/Ollama-optional-fff)](https://ollama.com/)

**Active track: GRE** · IELTS & TOEFL are placeholders until the GRE workflow is complete

[Features](#features) · [Status](#status) · [Quick start](#quick-start) · [API](#api) · [Roadmap](#roadmap)

</div>

---

## About

Monorepo for a multi-exam practice product:

| App | Path | Stack |
| --- | --- | --- |
| Web client | [`test-taker-frontend`](https://github.com/Shitdroid/test-taker-frontend) | Next.js 16, React 19, Tailwind v4 |
| API | [`test-taker-backend`](https://github.com/Shitdroid/test-taker-backend) | FastAPI, Pydantic, optional Ollama |

**Vision:** GRE + IELTS + TOEFL on one client, API, worker, and storage stack (timed simulation, CoT grading, analytics).

**Now:** ship a **full GRE loop** first — Quant, Verbal, Analytical Writing, Full Practice Test — then reuse those layers for IELTS and TOEFL.

```mermaid
flowchart LR
  landing[Home] --> gre[GRE modes]
  gre --> quant[Quant]
  gre --> verbal[Verbal]
  gre --> awa[AWA]
  gre --> full[Full test]
  quant --> results[Score + explain]
  verbal --> results
  awa --> results
  full --> results
  results --> history[Attempt history]
```

A **complete GRE workflow** means: all four modes, timers, explanations, AWA 0–6 rubric, scaled 130–170 scores, saved attempts, and a dashboard. IELTS/TOEFL stay “coming soon” until that loop exists.

---

## Features

| | GRE (working end to end) | Later |
| --- | --- | --- |
| **Quant** | All GRE formats, geometry figures, data-interpretation sets (bar/line/pie/table), on-screen calculator, timed tests | More chart types, fraction-box entry |
| **Verbal** | Single/multi choice, 2- and 3-blank text completion, passage sets with select-a-sentence | Sentence equivalence as its own format, longer passages |
| **AWA** | Timed Issue essay (20 prompts), autosave, AI scoring in the background (0–6, half-point bands); if the AI is offline the essay is kept and no score is invented | Argument task, calibrated rubric grader |
| **Timed tests** | Server-side sessions: essay + 2 verbal + 2 quant (or a single section), server-owned countdown, autosave, flag/review palette, auto-submit at zero, section-level adaptivity, report with answers and explanations only after the test ends. Standard (first section 12 questions, second 15; verbal 18 + 23 min, quant 21 + 26 min, essay 30 min) or short (6 per section). Passage and chart sets (3 questions sharing one passage or exhibit) are kept together. | Item-level adaptivity, real ETS equating |
| **Scores** | **Estimated** 130–170 from a difficulty-weighted percentage mapped linearly. It is a progress indicator, not an ETS-equated score. | IRT calibration from real response data |
| **Progress** | `/progress`: score trend, accuracy by topic/format/difficulty, weakest topics, 30-day activity (rolled up in `user_stats`) | Spaced repetition on missed topics |
| **Content review** | "Report a problem" on practice questions and in the test report; 3 different students reporting hides a question until a reviewer decides; `/admin/review` queue (reports, response-based flags, author doubts) with keep / retire / relabel | Review assignments, editing questions in the browser |
| **Answer secrecy** | Question responses never include the answer key or explanation; both come back from the submit endpoint. If the API is down the UI shows an error with a retry button (no offline questions). Each served question can be graded once. | — |
| **IELTS / TOEFL** | Holding pages + stub APIs | Listening/Speaking via WhisperX + Kokoro |

---

## Status

Honest snapshot of this repo vs the target platform.

| | In the repo today | Not built yet |
| --- | --- | --- |
| UI | Login/signup, GRE hub, untimed practice, timed exam runner (`/gre/session/[id]`), report, progress page | Browser-tested E2E suite, mobile polish |
| API | Practice routes (login required, one graded attempt per question served), timed sessions, stats, JWT auth | Rate limiting, httpOnly cookies, email reset |
| AI | Optional Ollama + embedded bank | DeepSeek CoT grader, Celery workers |
| Data | Bank of ~244 hand-written questions (134 verbal, 40 quant, 30 multi-blank text completion, 36 passage-set items) + 20 essay prompts, seeded from `app/data/bank/*.json`; computed quant questions (about 85 templates over every quant topic plus geometry figures and data-interpretation sets, stocked a fixed number per template and served by topic weight, so no topic or shape dominates); an AI-generated pool; one canonical topic list so the progress page has a single bar per topic; SQLAlchemy (SQLite dev / Postgres). The hand-written items are validated structurally by tests but have **not** been reviewed by a psychometrician or a second human. | Human-reviewed bank, Alembic migrations, object storage |
| Other exams | Stub routers (`/api/ielts`, `/api/toefel`) | Full modules |

> `scripts/dev.sh` runs the API on **8000** and the web app on 3000 and sets the URL for you. To run by hand, set `NEXT_PUBLIC_API_BASE_URL=http://localhost:8000` in `test-taker-frontend/.env.local`.  
> The API loads `test-taker-backend/.env` itself. In production set `APP_ENV=production` and a `SECRET_KEY` of 32+ characters; in development a missing `SECRET_KEY` falls back to a random per-process key. Browser origins are allowed via `CORS_ORIGINS`.  
> **Question pool:** on startup the API seeds the bank into the DB and, in the background, tops each track up to `POOL_TARGET_PER_TRACK` (default 10) AI questions. Users are served questions they have not answered yet; when a user has seen `POOL_SEEN_RATIO` (50%) of a section, or fewer than `POOL_MIN_UNSEEN` remain, another `POOL_BATCH_SIZE` is generated. Each generated question is solved a second time blind and kept only if the answers agree (`OLLAMA_VERIFY`). `GET /api/gre/pool/status` shows pool sizes and the last AI error. Live generation uses `think: false`; the batch uses `OLLAMA_BATCH_THINK`.  
> **Question formats.** All four GRE formats are supported end to end (`type` on every question): `single` (select one), `multi` (select one or more, exact set required, no partial credit), `numeric` (typed integer, decimal or fraction; `0.5`, `1/2` and `2/4` are the same answer) and `qc` (Quantitative Comparison: Quantity A / Quantity B with the four fixed choices). Verbal also has `tc` (text completion: one word per blank for 2 or 3 blanks, all blanks must be right) and `sentence` (click the sentence in the passage that answers the question). Questions can belong to a set (`setId`/`setOrder`) sharing a `passage` or a chart exhibit (`figure.kind = "chart"`, computed in `app/services/data_interpretation.py` so the answer keys are derived from the drawn numbers). Text completion and passage sets come from the bank only; the AI does not generate them yet. Grading lives in `app/services/grading.py`; malformed input (e.g. `banana` for a numeric question) is rejected with a 422 instead of being marked wrong.
>
> **Computed quant questions** need no LLM, so quant never runs dry. Python picks parameters and derives the answer, so the key is correct by construction, and tests re-derive every key independently (`tests/`). Geometry (with a validated figure spec drawn as SVG by `src/components/Figure.tsx`): right triangles, circles, sectors, coordinate distance/midpoint/slope, similar triangles, square-minus-circle shaded area, inscribed angles, parallel lines and transversals, parallelogram/trapezoid area, box volume and surface area; many are randomly asked as Numeric Entry. QC: fractions, percents, roots, a right-triangle comparison, and "variable" families whose answer (including "cannot be determined") is found by evaluating both quantities over the allowed values of x. Select-all: primes, common multiples, factors, triangle third side, absolute value. Numeric: discount, mean, median, linear equation, work, ratio, fraction-of, probability, speed. Since the first version the registry has grown to about 85 templates covering arithmetic, fractions, percents, ratios, rates and work, exponents and roots, number properties, algebra, word problems, statistics, probability and counting, in all four formats (select one is no longer geometry only). Question picking is balanced by topic (`TOPIC_WEIGHTS` in `topics.py`; geometry about 22% of quant), and each template keeps a capped stock (`POOL_PER_TEMPLATE`). The LLM generates single-choice and numeric quant, and for verbal single-choice, Sentence Equivalence (6 options, exactly 2 correct) and select-all Reading Comprehension; every model answer is checked by an independent blind solve in the same format. Tests: `cd test-taker-backend && .venv/bin/python -m unittest discover -s tests`.
> If AI generation fails, the API logs it (`[app.ai]` / `[app.pool]`) and the UI shows an "AI unavailable" banner with the reason.  
> Essay scoring: in timed tests, if the Ollama grader is unreachable the essay is kept, no score is invented, and the report offers "Try scoring again". The legacy untimed `/api/gre/analytical/submit` returns a **length-based estimate** (`gradedBy: "heuristic"`), labelled as such and not saved to history.  
> TOEFL routes are spelled **`toefel`** in this codebase.

---

## Quick start

**Requires:** Node.js 20.9+, Python 3.10+, git. [Ollama](https://ollama.com/) is optional (AI questions and essay scoring only).

### The short way (macOS / Linux / WSL)

```bash
git clone --recurse-submodules <this repo>
cd AI-Test-Taker
scripts/setup.sh     # venv + pip + npm ci, creates .env (with a fresh SECRET_KEY) and .env.local
scripts/dev.sh       # API on :8000, web on :3000; Ctrl+C stops both
```

Open [http://localhost:3000](http://localhost:3000), sign up, and start practising. The API docs are at [http://localhost:8000/docs](http://localhost:8000/docs).
If a port is taken: `API_PORT=8011 WEB_PORT=3011 scripts/dev.sh` (and the same `API_PORT` when running setup). `scripts/check.sh` runs the backend tests, type-check, lint and a production build.

On first start the API creates a SQLite database (`test-taker-backend/gre_test_taker.db`), loads the question bank and generates computed questions, which takes a few seconds. Without Ollama everything works except AI-generated questions and essay scoring, and the UI says so.

### The manual way (any OS)

```bash
# API
cd test-taker-backend
python -m venv .venv
# Windows: .venv\Scripts\Activate.ps1      macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env                       # set SECRET_KEY, see test-taker-backend/README.md
uvicorn main:app --reload --port 8000

# Web app (second terminal)
cd test-taker-frontend
npm ci
cp .env.example .env.local                 # NEXT_PUBLIC_API_BASE_URL=http://localhost:8000
npm run dev
```

### Model choice (local benchmark, CPU-bound machine)

Measured on the installed Ollama models with the real pipeline (generate → validate → blind re-solve), graded by hand:

| Model | Speed | Quality |
| --- | --- | --- |
| `qwen3.8` (27B) | >10 min for one question | unusable here |
| `mimo-v2.6:9b` | ~65s/question, ~7 tok/s | best verbal (natural GRE-style items); quant keys often wrong without thinking |
| `gemma4:e2b` | ~20s (no think), ~85s (think) | verbal weak (no question stems); **quant 4/4 correct with thinking** |
| `qwen3:1.7b` | ~10s | fast but copies examples and mis-keys answers |

So: verbal → `mimo-v2.6:9b`, quant → `gemma4:e2b` **with thinking** (background batch only), essays → `mimo-v2.6:9b`. Override with `OLLAMA_MODEL`, `OLLAMA_MODEL_QUANT`, `OLLAMA_MODEL_VERBAL`, `OLLAMA_AWA_MODEL`.

### 3. Local LLM (optional)

```bash
ollama pull mimo-v2.6:9b && ollama pull gemma4:e2b   # or set the OLLAMA_MODEL* variables to models you have
ollama serve
```

When Ollama is up, Quant/Verbal questions are generated in the background into the question pool; otherwise the question bank and computed questions are used and the UI shows why AI is unavailable.

---

## API

| Method | Path | Notes |
| --- | --- | --- |
| `GET` | `/api/health` | Service health |
| `GET` | `/api/gre/health` | GRE health |
| `POST` | `/api/gre/quant/question` | Quant item |
| `POST` | `/api/gre/quant/submit` | `{ questionId, selectedAnswer }` |
| `POST` | `/api/gre/verbal/question` | Verbal item |
| `POST` | `/api/gre/verbal/submit` | `{ questionId, selectedAnswer }` |
| `POST` | `/api/gre/analytical/prompt` | AWA prompt (legacy, unused by the UI) |
| `POST` | `/api/gre/analytical/submit` | `{ prompt, response }` (legacy, unused by the UI) |
| `POST` | `/api/gre/sessions` | `{ kind: quant\|verbal\|awa\|full, size: short\|standard }`; 409 with `sessionId` if one is open |
| `GET` | `/api/gre/sessions`, `/api/gre/sessions/{id}` | Open + recent sessions; full state (the report appears only when finished) |
| `POST` | `/api/gre/sessions/{id}/sections/{i}/start` · `/submit` · `/regrade` | Start the clock; grade a section; retry essay scoring |
| `PUT` | `/api/gre/sessions/{id}/answers` | Autosave `{ questionId, answer, flagged?, timeSpentSeconds? }` (no feedback) |
| `POST` | `/api/gre/sessions/{id}/finish` · `/abandon` | End early (rest skipped) / discard |
| `GET` | `/api/gre/stats/summary` | Progress dashboard data |
| `POST` | `/api/gre/full-test/question` | Mixed MCQ |
| `POST` | `/api/gre/full-test/submit` | Mixed MCQ score |
| `POST` | `/api/gre/question` | Legacy → full-test question |
| `POST` | `/api/gre/submit` | Legacy → full-test submit |
| `GET` / `POST` | `/api/ielts/*`, `/api/toefel/*` | Stubs (`coming_soon`) |

More detail: [`test-taker-backend/README.md`](./test-taker-backend/README.md)

---

## Project layout

```text
gre-ielts-practice/
├── test-taker-frontend/     # Next.js UI
│   └── src/app/gre/         # quant · verbal · analytical · full-test
└── test-taker-backend/      # FastAPI
    └── app/routers/         # gre.py (live) · ielts.py · toefel.py (stubs)
```

---

## Tech stack

| Layer | Now | Target (full platform) |
| --- | --- | --- |
| UI | Next.js 16, React 19, Tailwind v4 | Same + Vercel |
| API | FastAPI | Same + Render / HF Spaces |
| LLM | Ollama (`llama3.1` / `qwen2.5:7b`) | + DeepSeek-R1 via Hugging Face |
| Jobs | Synchronous request path | Celery + Redis |
| Data | Local Python bank | Supabase (Postgres) + MongoDB Atlas |
| Audio | — | WhisperX STT, Kokoro-82M TTS (IELTS/TOEFL) |

<details>
<summary><strong>Target architecture</strong> (not all of this is running yet)</summary>

```text
Client (Next.js)  →  FastAPI gateway  →  Celery/Redis workers
                                      →  Postgres / Mongo / object storage
```

```mermaid
flowchart TD
    subgraph Client["Next.js"]
        UI[Exam runner]
        AWA[AWA editor]
        Dash[Dashboard]
    end
    subgraph Gateway["FastAPI"]
        Router[Routers]
        Service[Services]
    end
    subgraph Workers["Target workers"]
        Queue[Redis]
        Worker[Celery]
        LLM[Ollama / DeepSeek]
    end
    subgraph Storage["Target storage"]
        PG[Supabase]
        Mongo[MongoDB]
        S3[Object storage]
    end
    UI --> Router
    AWA --> Router
    Dash --> Router
    Router --> Service
    Service --> PG
    Service --> Mongo
    Service --> LLM
    Service --> Queue
    Queue --> Worker
    Worker --> LLM
```

**Target GRE sections**

- **Quant:** MCQ (one / one-or-more), numeric entry, data interpretation  
- **Verbal:** text completion, sentence equivalence, reading comprehension  
- **AWA:** Issue + Argument; CoT rubric (task, coherence, lexis, grammar) → 0.0–6.0  
- **Full test:** multi-section session → Quant/Verbal 130–170 + AWA band  

</details>

<details>
<summary><strong>Target Postgres schema</strong> (not provisioned)</summary>

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE test_sets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    exam_type VARCHAR(20) NOT NULL,      -- GRE | IELTS | TOEFL
    section_type VARCHAR(50) NOT NULL,
    difficulty VARCHAR(20) NOT NULL,
    is_public BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE questions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    test_set_id UUID NOT NULL REFERENCES test_sets(id) ON DELETE CASCADE,
    question_number INT NOT NULL,
    question_type VARCHAR(50) NOT NULL,
    points INT DEFAULT 1,
    passage_text TEXT,
    question_payload JSONB NOT NULL,
    grading_payload JSONB NOT NULL,
    explanation TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    exam_type VARCHAR(20) NOT NULL,
    overall_score NUMERIC(5, 2),
    started_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMPTZ
);

CREATE TABLE section_grades (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    attempt_id UUID NOT NULL REFERENCES user_attempts(id) ON DELETE CASCADE,
    section_type VARCHAR(50) NOT NULL,
    score NUMERIC(5, 2) NOT NULL,
    max_score NUMERIC(5, 2) NOT NULL,
    ai_feedback TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
```

</details>

---

## Roadmap

**Phase 1 — Complete GRE workflow (mostly done)**

- [x] GRE section pages + FastAPI routes, JWT auth, SQL database
- [x] Ollama generation + question pool + computed questions (server-side answer keys only)
- [x] All GRE item types: single, multi, numeric entry, quantitative comparison, multi-blank text completion, select-a-sentence, passage sets, data-interpretation sets, geometry figures
- [x] Timed multi-section full test (12 + 15 question sections, real time limits), server-owned clock, autosave, flag and review palette
- [x] On-screen quant calculator (order of operations, parentheses)
- [x] Issue essay with AI scoring in 0.5 bands (single-pass grader)
- [x] Estimated 130–170 scores, saved attempts, progress dashboard
- [ ] Item-level adaptivity and real score equating (scores are estimates)
- [ ] Human-reviewed, calibrated question bank (the current bank is untested on real students)
- [ ] AI generation for text completion and passage sets (bank-only today)
- [ ] CoT rubric grader for essays, with an eval set to measure it
- [ ] Spaced repetition on missed topics, "explain my mistake"
- [ ] Alembic migrations, CI, Docker Compose, rate limiting, httpOnly-cookie sessions, password reset
- [ ] Browser-tested E2E suite

**Phase 2 — Async + audio** — Celery/Redis, Kokoro-82M, WhisperX  

**Phase 3 — Other exams** — IELTS Academic/General, TOEFL iBT, Vercel + Render

---

## License

Proprietary prototype. All rights reserved.
