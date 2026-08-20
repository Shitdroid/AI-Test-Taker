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

| | GRE (building) | Later |
| --- | --- | --- |
| **Quant** | MCQ practice, explanations, Ollama or local bank | Numeric entry, data interpretation, timers |
| **Verbal** | MCQ practice + fallback | Text completion, sentence equivalence, RC panes |
| **AWA** | Issue prompts, word count, heuristic feedback | Issue + Argument, CoT rubric 0.0–6.0 |
| **Full test** | Mixed Quant/Verbal MCQs | Timed multi-section GRE + scaled report |
| **Resilience** | Frontend offline fallback if API is down | — |
| **IELTS / TOEFL** | Holding pages + stub APIs | Listening/Speaking via WhisperX + Kokoro |

---

## Status

Honest snapshot of this repo vs the target platform.

| | In the repo today | Not built yet |
| --- | --- | --- |
| UI | Track picker, GRE section pages, AWA editor | Timers, review palette, analytics dashboard |
| API | GRE question/submit routes | Auth, sessions, scaled scoring |
| AI | Optional Ollama + embedded bank | DeepSeek CoT grader, Celery workers |
| Data | In-memory Python bank | Supabase, MongoDB, object storage |
| Other exams | Stub routers (`/api/ielts`, `/api/toefel`) | Full modules |

> Frontend `.env.local.example` may show port **8001**. Run the API on **8000** and set `NEXT_PUBLIC_API_BASE_URL=http://localhost:8000`.  
> TOEFL routes are spelled **`toefel`** in this codebase.

---

## Quick start

**Requires:** Node.js 20+, Python 3.10+. [Ollama](https://ollama.com/) is optional.

### 1. API

```bash
cd test-taker-backend
python -m venv .venv
# Windows: .venv\Scripts\Activate.ps1
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Docs: [http://localhost:8000/docs](http://localhost:8000/docs)

### 2. Web app

```bash
cd test-taker-frontend
npm install
cp .env.local.example .env.local
```

```env
NEXT_PUBLIC_API_BASE_URL=http://localhost:8000
```

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000). If the API is down, GRE pages still run from local fallbacks.

### 3. Local LLM (optional)

```bash
ollama pull llama3.1   # or qwen2.5:7b
ollama serve
```

When Ollama is up, Quant/Verbal questions are generated as JSON; otherwise the bank in `app/data/gre.py` is used.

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
| `POST` | `/api/gre/analytical/prompt` | AWA prompt |
| `POST` | `/api/gre/analytical/submit` | `{ prompt, response }` |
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

**Phase 1 — Complete GRE workflow (active)**

- [x] GRE section pages + FastAPI routes
- [x] Ollama generation + bank + UI fallback
- [x] AWA editor + heuristic feedback
- [ ] Timers and test palette
- [ ] Full GRE item types (numeric entry, RC, …)
- [ ] CoT AWA 0.0–6.0 (Issue + Argument)
- [ ] Timed multi-section full test
- [ ] Attempts + 130–170 dashboard

**Phase 2 — Async + audio** — Celery/Redis, Kokoro-82M, WhisperX  

**Phase 3 — Other exams** — IELTS Academic/General, TOEFL iBT, Vercel + Render

---

## License

Proprietary prototype. All rights reserved.
