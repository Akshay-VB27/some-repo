# 📊 ContextCraft — Comprehensive Project Status & Reference Document

**Date of Update:** June 22, 2026  
**Current Phase:** Phase 10 (Seeding & Demo Ready) — Fully Complete  
**Tech Stack:** FastAPI + SQLAlchemy (Async) + PostgreSQL (pgvector) + Redis + React (TypeScript/Vite/Tailwind)  
**Repository Structure:** Monorepo with `backend/` and `frontend/` folders  

---

## 1. Project Overview

ContextCraft is a production-grade B2B AI SaaS platform built for small-to-medium businesses (SMBs) in India. It enables non-technical merchants to upload historical customer chats (.txt exports from WhatsApp), crawl business website URLs, or import catalog PDFs to train and deploy custom AI customer support agents in under 60 seconds. The agents interact with customers via the Meta WhatsApp Cloud API or an embeddable website chat widget, answering queries based strictly on the business's custom knowledge base.

### Architecture Overview

```mermaid
graph TD
    Client[Web Browser / WhatsApp Client] -->|HTTP/Webhooks| API[FastAPI Web Server]
    API -->|Async Tasks| Redis[Redis Session Store / Rate Limiter]
    API -->|ORM queries| DB[PostgreSQL + pgvector / SQLite fallback]
    API -->|RAG Ingestion| Scraper[Web Scraper & PDF Parser]
    API -->|Embeddings Generation| OpenAI[OpenAI Embedding API]
    API -->|Response Generation| Anthropic[Anthropic Claude API / Gemini fallback]
    
    subgraph Storage
        DB
        Redis
    end
```

---

## 2. Planned vs. Done vs. Remaining

### Completed (Phases 0–10)
- [x] **Phase 0: Project Scaffold & DevOps**: Configured Docker Compose, custom multi-stage Dockerfiles, structured logging, custom error handling, and a Redis sliding window rate-limiter.
- [x] **Phase 1: Database & Auth**: Formulated SQLAlchemy models for users, businesses, document chunks, queries, and analytics, with full JWT token creation and registration routes.
- [x] **Phase 2: RAG Ingestion & Retrieval**: Developed document scraping, PDF extracting, text chunking, OpenAI vector index embeddings generator, and Claude reasoning/escalation logic.
- [x] **Phase 3: Onboarding Pipeline**: Developed a multi-step setup wizard tracking status from intake to RAG vector database sync.
- [x] **Phase 4: WhatsApp Integration**: Implemented Meta Cloud API endpoints, webhook verification, signature verification, and async reply handlers.
- [x] **Phase 5: Website Chat Widget**: Developed an embeddable floating chat bubble `widget.js` script client and rate-limited widget reply APIs.
- [x] **Phase 6: Analytics Engine**: Coded aggregated statistical database metrics, hourly/weekly chat trend parameters, and an estimated missed revenue loss calculator.
- [x] **Phase 7: Auto-Retrain Loop & Scheduler**: Integrated `APScheduler` cron jobs for Sunday snapshots and Monday model retraining.
- [x] **Phase 8: React Dashboard & Wizard Views**: Completed SPA landing, login, register, onboarding wizard, and analytics views with zero TypeScript compile errors.
- [x] **Phase 9: Production Verification**: Tested production Vite builds, Nginx SPA configurations, and Docker builds.
- [x] **Phase 10: Demo Scripts & Data Seeding**: Developed sample WhatsApp chat logs, a custom SQLite/PostgreSQL database seeder, and step-by-step walkthrough documentation.
- [x] **Free Tier AI Option**: Integrated a native fallback to the Google Gemini API (`gemini-1.5-flash` and `text-embedding-004`) using direct HTTP queries when `GEMINI_API_KEY` is present.

### In Progress
- None (All core sprint deliverables are complete).

### Not Started / Remaining
- [ ] **Phase 11 (Medium)**: Integrate native Voice-to-Text / WhatsApp Audio transcripts.
- [ ] **Phase 12 (Low)**: Add Instagram DM and Facebook Messenger webhook integrations.

---

## 3. How It's Built (Implementation Details)

### Backend Services Breakdown
1. **`embeddings.py`**: Manages OpenAI embedding calls and supports native fallback to Google's `text-embedding-004` (requesting 1536 output dimensions) via direct `httpx` POST calls. Includes similarity searching and database flushing.
2. **`rag_engine.py`**: Handles user query retrieval, context packaging, and response generation. Calls either Anthropic Claude 3.5 Sonnet or Gemini 1.5 Flash. Appends `ESCALATE` markers if the RAG context does not contain the answer.
3. **`analytics_service.py`**: Calculates total queries, answered queries, missed queries, hourly distributions, and estimated lost revenue. Fallbacks gracefully between PostgreSQL `EXTRACT` syntax and SQLite `strftime` syntax during test runs.
4. **`whatsapp_service.py`**: Interacts with the Meta Cloud API to send structured templates or text responses to users.
5. **`retrain_service.py`**: Automatically triggers training loops when merchants resolve missed queries, indexing new answers back to the vector tables.

### Database Schema (SQLAlchemy Models)
- **`User`** (`users`): Hashed passwords, email identifier, active status.
- **`Business`** (`businesses`): Link to owner ID, industry vertical, language code, WhatsApp phone details, custom website.
- **`DocumentChunk`** (`document_chunks`): Text content, 1536-dimensional vector embedding, content hash, document index, and source identifier.
- **`KnowledgeSource`** (`knowledge_sources`): Log tracking crawlers, WhatsApp logs, or uploaded PDFs.
- **`Query`** (`queries`): Customer question, generated response, was_answered boolean, and channel tracker (whatsapp/widget/api).
- **`MissedQuery`** (`missed_queries`): Grouped unanswered questions, query frequency, resolution status (pending/answered/dismissed), and merchant's answer.
- **`AnalyticsSnapshot`** (`analytics_snapshots`): Weekly aggregated snapshot statistics (week_start, query metrics, estimated lost revenue).

---

## 4. How to Run the Project (Local Setup)

### Prerequisites
- Docker & Docker Compose
- Python 3.11+ (if running natively)
- Node.js 20+ (if running natively)
- Google Gemini API Key (or OpenAI and Anthropic API keys)

### Step-by-Step Setup
1. **Clone & Config**:
   ```bash
   git clone https://github.com/Bhagat2678/AgentCraft.git
   cd AgentCraft
   cp backend/.env.example backend/.env
   ```
2. **Add API Keys** (Open `backend/.env`):
   ```env
   GEMINI_API_KEY=your_gemini_api_key  # Get free key from Google AI Studio
   ```
3. **Start Services**:
   ```bash
   docker compose up -d --build
   ```
4. **Seed Database**:
   ```bash
   docker compose exec backend python scripts/seed_demo_data.py
   ```

### Environment Variables

| Name | Description | Example Value | Required Y/N |
|------|-------------|---------------|--------------|
| `APP_ENV` | Environment identifier | `development` | Yes |
| `DATABASE_URL` | SQLAlchemy Connection URL | `sqlite+aiosqlite:///dev.db` | Yes |
| `GEMINI_API_KEY` | Free API Key for Google Gemini | `AIzaSy...` | Yes (or OpenAI/Anthropic keys) |
| `JWT_SECRET_KEY` | Signing key for authentication tokens | `secure-signing-key` | Yes |
| `WHATSAPP_VERIFY_TOKEN` | Callback verification string | `my-verify-token-123` | No |

---

## 5. API / Endpoints Reference

<details>
<summary><b>Click to expand Endpoints Reference</b></summary>

### Authentication
- `POST /api/v1/auth/register`: Create a new user account.
- `POST /api/v1/auth/login`: Authenticate and obtain access/refresh JWT tokens.

### Widget Chat
- `GET /api/v1/chat/{business_id}/info`: Fetches widget welcome banner greetings in the matching language.
- `POST /api/v1/chat/{business_id}`: Standard web widget query endpoint (Rate limited to 30 requests/min).

### WhatsApp Webhooks
- `GET /api/v1/webhooks/whatsapp/{business_id}`: Meta Webhook subscriber challenge verifier.
- `POST /api/v1/webhooks/whatsapp/{business_id}`: Receives incoming customer messages.

### Merchant Analytics Dashboard
- `GET /api/v1/analytics/{business_id}/weekly`: Retrieves historical query volume trends.
- `GET /api/v1/analytics/{business_id}/missed-queries`: Lists unresolved questions.
- `POST /api/v1/analytics/{business_id}/missed-queries/{id}/answer`: Merchant answers a query, triggering RAG update.

</details>

---

## 6. Authentication & Login Examples

### JWT Auth Flow
The API uses OAuth2 Bearer token authentication.

#### 1. Login Request
`POST /api/v1/auth/login` (application/x-www-form-urlencoded)
- **Username**: `demo@contextcraft.ai`
- **Password**: `password123`

#### 2. Authenticated Header Usage
```http
Authorization: Bearer <access_token_jwt_string>
```

---

## 7. Test Cases

All backend tests are configured to use an in-memory SQLite database setup.

### How to Run Tests
Navigate to the `backend/` directory:
```bash
python -m pytest
```
*Current Status: 26 passed, 0 failed, 19 warnings.*

---

## 8. Deployment

- **Hosting platform**: Ready for Railway (configs specified in `railway.toml`) or Docker-based VPS environments.
- **Docker Production**: Uses multi-stage builds (`target: production`) stripping development modules, run by Nginx (frontend) and Uvicorn/Gunicorn (backend).

---

## 9. Architectural Decisions Log (ADR)

- **ADR 01: pgvector for Vector Storage**: Avoided external ChromaDB deployment dependencies by utilizing PostgreSQL's native `pgvector` extension.
- **ADR 02: Dynamic Dialect fallbacks**: Integrated SQLite SQL conversions (such as date formats) in `analytics_service.py` to support developer SQLite workflows alongside PostgreSQL production builds.
- **ADR 03: Direct HTTP REST calls for Gemini API**: Swapped Python SDK calls for lightweight, standalone HTTP POST calls to the Gemini REST API endpoints, bypassing library upgrade installation issues.
