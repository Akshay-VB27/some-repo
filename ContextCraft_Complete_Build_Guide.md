# ContextCraft — Complete Build Guide
### AI-Powered Custom Chatbots for Non-Tech Indian Businesses
**Version:** 1.0.0  
**Author:** ContextCraft Dev Team  
**Last Updated:** May 2026  
**Stack:** FastAPI + React + Claude API + ChromaDB + Supabase + WhatsApp Cloud API

---

## TABLE OF CONTENTS

1. [Project Overview](#1-project-overview)
2. [Architecture Deep Dive](#2-architecture-deep-dive)
3. [Environment Setup](#3-environment-setup)
4. [Phase 0 — Project Scaffold & DevOps](#phase-0--project-scaffold--devops)
5. [Phase 1 — Database & Auth (Supabase)](#phase-1--database--auth-supabase)
6. [Phase 2 — RAG Engine (Core Intelligence)](#phase-2--rag-engine-core-intelligence)
7. [Phase 3 — Onboarding Pipeline (60-second magic)](#phase-3--onboarding-pipeline-60-second-magic)
8. [Phase 4 — WhatsApp Integration](#phase-4--whatsapp-integration)
9. [Phase 5 — Website Widget](#phase-5--website-widget)
10. [Phase 6 — Analytics Engine](#phase-6--analytics-engine)
11. [Phase 7 — Auto-Retrain Loop](#phase-7--auto-retrain-loop)
12. [Phase 8 — React Frontend Dashboard](#phase-8--react-frontend-dashboard)
13. [Phase 9 — Docker, Deployment & CI/CD](#phase-9--docker-deployment--cicd)
14. [Phase 10 — Demo Preparation & Polish](#phase-10--demo-preparation--polish)
15. [API Reference](#api-reference)
16. [Environment Variables Reference](#environment-variables-reference)
17. [Troubleshooting Guide](#troubleshooting-guide)
18. [Progress Report Template](#progress-report-template)

---

## 1. PROJECT OVERVIEW

### What is ContextCraft?
ContextCraft is a B2B SaaS platform that lets any non-technical Indian business owner deploy a custom AI chatbot — trained on their own business data — to WhatsApp, Instagram DMs, and their website. Setup takes under 60 seconds.

### Core Problem
97% of Indian enterprises cannot implement AI due to talent shortages. Tools exist, but the implementation bridge doesn't. ContextCraft IS that bridge.

### How It Works (User Journey)
```
Business owner answers 5 questions
        ↓
System ingests: website + WhatsApp chats + PDFs
        ↓
RAG pipeline chunks, embeds, stores all data
        ↓
Custom chatbot deployed in owner's language
        ↓
Live on WhatsApp/Website in < 60 seconds
        ↓
Weekly self-improvement loop via missed query analysis
```

### Key Differentiators
- **Zero hallucination:** Bot only answers from business's own data
- **Zero tech skill required:** Voice/text 5-question wizard
- **Self-improving:** Auto-retrain loop every week
- **Multilingual:** Hindi, Tamil, Gujarati, Telugu, Kannada, English
- **Analytics:** Missed revenue quantification per week

---

## 2. ARCHITECTURE DEEP DIVE

```
┌─────────────────────────────────────────────────────────┐
│                    FRONTEND (React)                      │
│   Onboarding Wizard │ Dashboard │ Widget Preview         │
└──────────────────────────┬──────────────────────────────┘
                           │ REST / WebSocket
┌──────────────────────────▼──────────────────────────────┐
│                  BACKEND (FastAPI)                       │
│                                                          │
│  /onboard    /chat    /webhook   /analytics   /retrain   │
│                                                          │
│  ┌──────────┐  ┌────────────┐  ┌─────────────────────┐  │
│  │ Scraper  │  │ RAG Engine │  │ WhatsApp Handler    │  │
│  │(BS4+req) │  │(LangChain) │  │(Meta Cloud API)     │  │
│  └────┬─────┘  └─────┬──────┘  └──────────┬──────────┘  │
│       │              │                     │             │
│  ┌────▼──────────────▼─────────────────────▼──────────┐  │
│  │              EMBEDDINGS LAYER                       │  │
│  │         OpenAI text-embedding-3-small               │  │
│  └────────────────────────┬────────────────────────────┘  │
│                           │                              │
│  ┌────────────────────────▼────────────────────────────┐  │
│  │              VECTOR STORE (ChromaDB)                 │  │
│  │    Collection per business_id                        │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                          │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              LLM (Claude Sonnet 4.6)                 │  │
│  │    System prompt scoped to business context          │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────┐
│               DATABASE (Supabase / PostgreSQL)           │
│   businesses │ queries │ missed_queries │ analytics      │
└─────────────────────────────────────────────────────────┘
```

### Data Flow for a Customer Query
```
Customer sends WhatsApp message
        ↓
Meta Cloud API → POST /webhook/whatsapp/{business_id}
        ↓
Embed query → vector similarity search on business's ChromaDB collection
        ↓
Top 3 chunks retrieved → injected into Claude system prompt
        ↓
Claude generates response (ONLY from business context)
        ↓
Response sent back via WhatsApp API
        ↓
Query + response logged to PostgreSQL
        ↓
If unanswered → flagged as missed_query for weekly retrain
```

---

## 3. ENVIRONMENT SETUP

### Prerequisites
```
Python 3.11+
Node.js 20+
Docker + Docker Compose
Git
A Meta Developer Account (free)
A Supabase account (free)
An Anthropic API key
An OpenAI API key (embeddings only, very cheap)
```

### Install global tools
```bash
# Python
pyenv install 3.11.9
pyenv global 3.11.9

# Node
nvm install 20
nvm use 20

# Poetry (Python dependency management)
curl -sSL https://install.python-poetry.org | python3 -

# pnpm (faster than npm)
npm install -g pnpm
```

---

---

# PHASE 0 — Project Scaffold & DevOps

**Goal:** Monorepo structure, linting, pre-commit hooks, Docker Compose, .env setup  
**Time estimate:** 30 minutes  
**Owner:** Lead dev / DevOps

---

## Phase 0 — Step-by-Step Instructions

### Step 1: Create monorepo structure
```bash
mkdir contextcraft && cd contextcraft
git init

mkdir -p backend/{app/{api,core,services,models,utils},tests}
mkdir -p frontend/src/{pages,components,hooks,lib}
mkdir -p widget
mkdir -p infra

touch backend/app/__init__.py
touch README.md docker-compose.yml .env.example .gitignore
```

### Step 2: Backend pyproject.toml
```bash
cd backend
poetry init --name contextcraft-backend --python "^3.11" -n
poetry add fastapi uvicorn[standard] anthropic openai langchain \
  langchain-community langchain-openai chromadb \
  beautifulsoup4 requests supabase python-multipart \
  python-dotenv pydantic-settings apscheduler httpx \
  pypdf python-jose[cryptography] passlib[bcrypt]
poetry add --group dev pytest pytest-asyncio httpx black ruff
```

### Step 3: Frontend scaffold
```bash
cd ../frontend
pnpm create vite . --template react
pnpm install
pnpm add react-router-dom axios recharts lucide-react \
  @tanstack/react-query clsx tailwind-merge
pnpm add -D tailwindcss postcss autoprefixer
npx tailwindcss init -p
```

### Step 4: docker-compose.yml
```yaml
version: '3.9'
services:
  backend:
    build: ./backend
    ports: ["8000:8000"]
    env_file: .env
    volumes:
      - ./backend:/app
      - chroma_data:/app/chroma_db
    depends_on: [redis]

  frontend:
    build: ./frontend
    ports: ["5173:5173"]
    env_file: .env

  redis:
    image: redis:7-alpine
    ports: ["6379:6379"]

volumes:
  chroma_data:
```

### Step 5: .env.example
```env
# Anthropic
ANTHROPIC_API_KEY=sk-ant-...

# OpenAI (embeddings only)
OPENAI_API_KEY=sk-...

# Supabase
SUPABASE_URL=https://xxxx.supabase.co
SUPABASE_KEY=eyJ...
SUPABASE_SERVICE_KEY=eyJ...

# WhatsApp
WHATSAPP_VERIFY_TOKEN=your_random_verify_token
WHATSAPP_APP_SECRET=...
WHATSAPP_PHONE_NUMBER_ID=...

# App
SECRET_KEY=your_jwt_secret_key_here_32chars
ENVIRONMENT=development
BASE_URL=https://your-domain.railway.app
```

### Step 6: .gitignore
```
.env
__pycache__/
*.pyc
.venv/
chroma_db/
node_modules/
dist/
.DS_Store
```

---

## 📋 PHASE 0 PROMPT (for Claude Code / AI pair programmer)

```
You are an expert Python/FastAPI developer setting up a production-grade monorepo called "ContextCraft".

CONTEXT: ContextCraft is a RAG-based AI chatbot platform for Indian SMBs. It uses FastAPI backend, React frontend, ChromaDB vector store, Claude API for LLM, OpenAI for embeddings, and Supabase for database/auth.

TASK: Set up the complete project scaffold with the following structure:

backend/
├── app/
│   ├── __init__.py
│   ├── main.py              # FastAPI app factory with CORS, routers, lifespan
│   ├── config.py            # Pydantic Settings class reading from .env
│   ├── api/
│   │   ├── __init__.py
│   │   ├── routes/
│   │   │   ├── onboarding.py
│   │   │   ├── chat.py
│   │   │   ├── whatsapp.py
│   │   │   ├── analytics.py
│   │   │   └── auth.py
│   ├── core/
│   │   ├── security.py      # JWT helpers
│   │   └── deps.py          # FastAPI dependency injection
│   ├── services/
│   │   ├── rag_engine.py
│   │   ├── scraper.py
│   │   ├── embeddings.py
│   │   ├── whatsapp_service.py
│   │   └── retrain_service.py
│   ├── models/
│   │   ├── business.py      # Pydantic models
│   │   └── query.py
│   └── utils/
│       ├── text_chunker.py
│       └── file_parser.py

REQUIREMENTS:
1. main.py must use FastAPI lifespan context manager (not deprecated on_event)
2. config.py must use pydantic-settings BaseSettings with all env vars typed
3. CORS must allow localhost:5173 and the BASE_URL env var
4. All routes must be prefixed with /api/v1
5. Include a /health endpoint returning {"status": "ok", "version": "1.0.0"}
6. Use Python type hints everywhere
7. No placeholder comments — write real, working skeleton code with proper imports

Generate all files completely. Do not truncate.
```

---

## ✅ Phase 0 Completion Checklist
- [ ] Monorepo folder structure created
- [ ] `backend/pyproject.toml` with all dependencies
- [ ] `frontend/` Vite+React scaffold initialized
- [ ] `docker-compose.yml` working
- [ ] `.env.example` with all variables documented
- [ ] `backend/app/main.py` with lifespan, CORS, routers
- [ ] `backend/app/config.py` with pydantic-settings
- [ ] `/health` endpoint returns 200
- [ ] `git init` + initial commit

---

---

# PHASE 1 — Database & Auth (Supabase)

**Goal:** Schema design, Supabase tables, RLS policies, auth endpoints  
**Time estimate:** 45 minutes  
**Owner:** Backend dev

---

## Phase 1 — Database Schema

### Run in Supabase SQL Editor:
```sql
-- BUSINESSES TABLE
CREATE TABLE businesses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID REFERENCES auth.users(id),
  name TEXT NOT NULL,
  language TEXT DEFAULT 'en',
  website_url TEXT,
  whatsapp_phone TEXT,
  owner_phone TEXT,
  industry TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- QUERIES TABLE (every chat interaction logged)
CREATE TABLE queries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
  channel TEXT CHECK (channel IN ('whatsapp', 'widget', 'api')),
  customer_identifier TEXT,  -- phone or session id
  query_text TEXT NOT NULL,
  response_text TEXT,
  was_answered BOOLEAN DEFAULT true,
  response_time_ms INTEGER,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- MISSED QUERIES (unanswered, flagged for retrain)
CREATE TABLE missed_queries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
  query_text TEXT NOT NULL,
  frequency INTEGER DEFAULT 1,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'answered', 'dismissed')),
  owner_answer TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- KNOWLEDGE SOURCES (tracks what data was ingested)
CREATE TABLE knowledge_sources (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
  source_type TEXT CHECK (source_type IN ('website', 'whatsapp', 'pdf', 'manual')),
  source_name TEXT,
  chunk_count INTEGER DEFAULT 0,
  last_ingested_at TIMESTAMPTZ DEFAULT now()
);

-- ANALYTICS SNAPSHOTS (weekly summaries)
CREATE TABLE analytics_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
  week_start DATE NOT NULL,
  total_queries INTEGER DEFAULT 0,
  answered_queries INTEGER DEFAULT 0,
  missed_queries INTEGER DEFAULT 0,
  peak_hour INTEGER,
  top_question TEXT,
  estimated_missed_revenue NUMERIC(10,2),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- INDEXES
CREATE INDEX idx_queries_business_id ON queries(business_id);
CREATE INDEX idx_queries_created_at ON queries(created_at);
CREATE INDEX idx_missed_queries_business_id ON missed_queries(business_id);
CREATE INDEX idx_missed_queries_status ON missed_queries(status);

-- ROW LEVEL SECURITY
ALTER TABLE businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE queries ENABLE ROW LEVEL SECURITY;
ALTER TABLE missed_queries ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can only see their own businesses"
  ON businesses FOR ALL
  USING (owner_id = auth.uid());

CREATE POLICY "Businesses can see their own queries"
  ON queries FOR ALL
  USING (business_id IN (
    SELECT id FROM businesses WHERE owner_id = auth.uid()
  ));
```

---

## 📋 PHASE 1 PROMPT

```
You are a senior backend engineer building the database and auth layer for ContextCraft.

CONTEXT: We use Supabase (PostgreSQL + Auth). The schema is already created (tables: businesses, queries, missed_queries, knowledge_sources, analytics_snapshots). Now build the FastAPI auth and business management layer.

TASK: Build the following files completely:

1. backend/app/core/security.py
   - create_access_token(data: dict, expires_delta: timedelta) -> str
   - verify_token(token: str) -> dict
   - Use python-jose with HS256, read SECRET_KEY from config

2. backend/app/core/deps.py  
   - get_current_user(token: Annotated[str, Depends(oauth2_scheme)]) -> dict
   - get_supabase_client() -> Client  (yields Supabase client)
   - get_current_business(business_id: str, current_user: dict) -> dict
     (verifies the business belongs to the current user)

3. backend/app/api/routes/auth.py
   - POST /api/v1/auth/register: {email, password, name} → creates Supabase user + returns JWT
   - POST /api/v1/auth/login: {email, password} → validates + returns JWT
   - GET /api/v1/auth/me: returns current user profile

4. backend/app/models/business.py
   - Pydantic models: BusinessCreate, BusinessOut, BusinessUpdate
   - All fields typed, no Optional without defaults

5. backend/app/api/routes/businesses.py
   - POST /api/v1/businesses: create business (inserts to Supabase)
   - GET /api/v1/businesses: list user's businesses
   - GET /api/v1/businesses/{id}: get single business
   - PATCH /api/v1/businesses/{id}: update business

REQUIREMENTS:
- Use Supabase Python client, not raw psycopg2
- Protect all business routes with get_current_user dependency
- Return proper HTTP status codes (201 for create, 404 for not found)
- All responses must be typed with Pydantic response_model
- Handle Supabase exceptions gracefully with try/except

Generate all files completely with zero truncation.
```

---

## ✅ Phase 1 Completion Checklist
- [ ] All 5 tables created in Supabase
- [ ] RLS policies active and tested
- [ ] JWT auth working (register/login/me)
- [ ] Business CRUD endpoints working
- [ ] Postman/httpie collection to test all auth endpoints
- [ ] `GET /api/v1/health` still returns 200

---

---

# PHASE 2 — RAG Engine (Core Intelligence)

**Goal:** The complete ingestion and retrieval pipeline — this is the heart of ContextCraft  
**Time estimate:** 3–4 hours  
**Owner:** ML/Backend dev

---

## Phase 2 — Detailed Architecture

```
INGESTION PIPELINE
──────────────────
Raw text (website/PDF/WhatsApp)
        ↓
text_chunker.py: RecursiveCharacterTextSplitter (chunk=500, overlap=50)
        ↓
embed_chunks(): OpenAI text-embedding-3-small
        ↓
ChromaDB: store with business_id as collection name
        ↓
knowledge_sources table updated

RETRIEVAL PIPELINE
──────────────────
User query (string)
        ↓
embed_query(): same OpenAI embedding model
        ↓
vectorstore.similarity_search(query, k=3) on business's collection
        ↓
Top 3 chunks → injected into Claude system prompt
        ↓
Claude generates response scoped to ONLY that context
        ↓
Response returned
```

---

## 📋 PHASE 2 PROMPT (Part A — Ingestion)

```
You are a senior ML/backend engineer building the RAG ingestion pipeline for ContextCraft.

CONTEXT: ContextCraft ingests business data (website text, WhatsApp exports, PDFs) and stores embeddings in ChromaDB per business. Uses OpenAI text-embedding-3-small for embeddings.

TASK: Build these files completely:

1. backend/app/utils/text_chunker.py
   - chunk_text(text: str, chunk_size: int = 500, overlap: int = 50) -> list[str]
   - Use langchain RecursiveCharacterTextSplitter
   - Filter out chunks < 50 chars
   - Return list of clean string chunks

2. backend/app/utils/file_parser.py
   - parse_whatsapp_export(file_content: str) -> str
     Parse WhatsApp .txt export format. Extract only message content (not timestamps/names).
     Group Q&A pairs where consecutive messages from different people form a pair.
     Return as formatted string: "Q: ...\nA: ...\n\n"
   
   - extract_pdf_text(pdf_bytes: bytes) -> str
     Use pypdf PdfReader. Extract text from all pages. Clean extra whitespace.
   
   - clean_text(text: str) -> str
     Remove unicode junk, normalize whitespace, remove URLs, strip HTML tags

3. backend/app/services/scraper.py
   - async scrape_website(url: str, max_pages: int = 10) -> str
     Use requests + BeautifulSoup4.
     Start from URL, follow internal links up to max_pages.
     Extract only: headings (h1-h4), paragraphs, list items.
     Skip: nav, footer, scripts, ads, cookie banners.
     Return concatenated clean text.

4. backend/app/services/embeddings.py
   - Class EmbeddingService:
     - __init__: initialize OpenAI client + ChromaDB client (persistent, path from config)
     - async ingest_chunks(business_id: str, chunks: list[str], source_type: str) -> int
       Batch embed chunks (batch size 100), store in ChromaDB collection named business_id.
       Metadata: {source_type, chunk_index, business_id}
       Return count of chunks stored.
     - async similarity_search(business_id: str, query: str, k: int = 3) -> list[str]
       Embed query, search business's collection, return top k page_content strings.
     - delete_business_data(business_id: str) -> None
       Delete ChromaDB collection for business_id.

REQUIREMENTS:
- Use async/await throughout
- Handle ChromaDB collection-not-found gracefully (return [] for search)
- Batch embedding calls to avoid rate limits
- Log progress with Python logging module
- Type hints on every function signature

Generate all files completely.
```

---

## 📋 PHASE 2 PROMPT (Part B — Retrieval / LLM)

```
You are a senior ML engineer building the RAG retrieval and LLM response layer for ContextCraft.

CONTEXT: We have ChromaDB with embeddings per business_id. Now build the service that takes a user query, retrieves relevant context, and generates a response using Claude API (claude-sonnet-4-6).

TASK: Build backend/app/services/rag_engine.py completely:

CLASS: RAGEngine
  
  INIT:
  - embedding_service: EmbeddingService
  - anthropic_client: anthropic.AsyncAnthropic()
  - language_prompts: dict mapping language codes to system prompt templates

  METHOD: async answer_query(
    business_id: str,
    query: str,
    language: str = "en",
    conversation_history: list[dict] = [],
    business_name: str = ""
  ) -> dict

  Returns: {
    "response": str,
    "was_answered": bool,
    "sources_found": int,
    "response_time_ms": int
  }
  
  LOGIC:
  1. Call embedding_service.similarity_search(business_id, query, k=3)
  2. If 0 sources found: set was_answered=False, return fallback message
  3. If sources found: build system prompt with context
  4. System prompt must:
     - Be in the language specified (en/hi/gu/ta/te/kn)
     - Tell Claude it is the customer support bot for {business_name}
     - Instruct it to ONLY answer from the provided context
     - Include a specific fallback: if answer not in context, respond with exactly:
       "ESCALATE: {original_query}" so we can detect it
     - Be warm, helpful, concise (max 3 sentences)
  5. Send to Claude with conversation_history as messages array
  6. Parse response: if starts with "ESCALATE:", set was_answered=False
  7. Track response time with time.monotonic()
  8. Return the dict

  METHOD: async generate_onboarding_tips(business_data: dict) -> str
  - Takes the ingested business data summary
  - Asks Claude to generate 5 example questions customers might ask
  - Returns as newline-separated string

LANGUAGE SUPPORT: Build system prompt templates for: en, hi, gu, ta, te, kn
Each template must instruct Claude to respond in that language.

REQUIREMENTS:
- Use anthropic.AsyncAnthropic() not sync client
- Handle anthropic.APIError and return graceful error response
- conversation_history format: [{"role": "user", "content": "..."}, ...]
- Max 4 turns of history to keep context window small

Generate the complete file.
```

---

## ✅ Phase 2 Completion Checklist
- [ ] `text_chunker.py` tested with 500+ word text
- [ ] `file_parser.py` — WhatsApp export parsed correctly
- [ ] `scraper.py` — Successfully scrapes a real website
- [ ] `embeddings.py` — Ingest + similarity_search working
- [ ] `rag_engine.py` — End-to-end query returns answer
- [ ] Test: "What is your return policy?" answered from ingested FAQ
- [ ] Test: Unknown question returns ESCALATE flag
- [ ] ChromaDB data persists across server restart

---

---

# PHASE 3 — Onboarding Pipeline (60-Second Magic)

**Goal:** The complete 5-question intake → ingest → chatbot-ready flow  
**Time estimate:** 2 hours  
**Owner:** Backend dev

---

## Phase 3 — What "Onboarding" Does

```
POST /api/v1/onboard
  Input: {name, language, website_url?, whatsapp_file?, pdf_files?, industry}
  
  Step 1: Create business record in Supabase
  Step 2: Parallel ingestion (asyncio.gather):
    - scrape_website(website_url) if provided
    - parse_whatsapp_export(file) if provided  
    - extract_pdf_text(pdf) if provided
  Step 3: Combine all text → chunk → embed → store in ChromaDB
  Step 4: Update knowledge_sources table
  Step 5: Generate embed token (used to deploy widget)
  Step 6: Return {business_id, widget_script, whatsapp_webhook_url, sample_questions}
```

---

## 📋 PHASE 3 PROMPT

```
You are a senior FastAPI engineer building the onboarding pipeline for ContextCraft.

CONTEXT: When a business owner completes the 5-question wizard, the backend must ingest all their data and return a ready-to-use chatbot. We want this to complete in under 60 seconds for typical inputs.

TASK: Build these files completely:

1. backend/app/api/routes/onboarding.py

   POST /api/v1/onboard
   - Accept: multipart/form-data
   - Fields: 
     * business_name: str
     * language: str (en/hi/gu/ta/te/kn)
     * website_url: Optional[str]
     * industry: Optional[str]
     * whatsapp_file: Optional[UploadFile] (.txt file)
     * pdf_files: Optional[list[UploadFile]] (.pdf files)
   - Auth: require valid JWT (get_current_user dependency)
   - Returns: OnboardingResult Pydantic model

   LOGIC:
   a. Create business in Supabase → get business_id
   b. Use asyncio.gather() to run ALL ingestion tasks in parallel:
      - scrape_website if URL provided
      - parse whatsapp file if uploaded
      - extract PDFs if uploaded
   c. Combine all text, chunk, embed, store in ChromaDB
   d. Update knowledge_sources table for each source
   e. Call rag_engine.generate_onboarding_tips() for sample questions
   f. Return: {
        business_id, 
        business_name,
        widget_script: '<script src="{BASE_URL}/widget.js" data-business-id="{id}"></script>',
        whatsapp_webhook_url: "{BASE_URL}/api/v1/webhook/whatsapp/{business_id}",
        total_chunks_ingested: int,
        sample_questions: list[str],
        status: "ready"
      }

   POST /api/v1/onboard/{business_id}/reingest
   - Re-runs ingestion for a business (same logic, replaces existing ChromaDB collection)
   - Useful after adding new data sources

   GET /api/v1/onboard/{business_id}/status
   - Returns knowledge source summary for a business
   - {sources: [{type, name, chunk_count, last_ingested_at}], total_chunks: int}

2. backend/app/models/business.py (update to add)
   - OnboardingResult Pydantic model with all response fields typed

REQUIREMENTS:
- File uploads must be read as bytes (await file.read())
- Use asyncio.gather for parallel processing
- Add progress logging at each step
- If scraping fails (bad URL etc), don't fail the whole request — skip + log
- Chunk count should be stored per source in knowledge_sources
- All file I/O must be async

Generate both files completely.
```

---

## ✅ Phase 3 Completion Checklist
- [ ] `POST /api/v1/onboard` accepts multipart form data
- [ ] Website scraping runs in parallel with PDF/WhatsApp parsing
- [ ] ChromaDB collection created with `business_id` as name
- [ ] `knowledge_sources` table updated after ingest
- [ ] Widget script and webhook URL returned in response
- [ ] Test: Full onboarding in < 60 seconds for a real business URL
- [ ] Sample questions generated by Claude

---

---

# PHASE 4 — WhatsApp Integration

**Goal:** Meta Cloud API webhook, message receive/send, escalation handling  
**Time estimate:** 2–3 hours (Meta setup can be tricky)  
**Owner:** Backend dev

---

## Phase 4 — Meta Cloud API Setup Steps

### Step 1: Create Meta App
```
1. Go to developers.facebook.com
2. Create App → Business type
3. Add WhatsApp product
4. Note your Phone Number ID and Access Token
5. Set WHATSAPP_VERIFY_TOKEN in your .env to any random string
```

### Step 2: Set Webhook URL
```
Your webhook: https://your-domain/api/v1/webhook/whatsapp/{business_id}

Meta requires:
- HTTPS (use ngrok for local dev: ngrok http 8000)
- GET endpoint for verification challenge
- POST endpoint for incoming messages
```

### Step 3: ngrok for local dev
```bash
ngrok http 8000
# Copy the https URL → use in Meta webhook settings
```

---

## 📋 PHASE 4 PROMPT

```
You are a senior backend engineer building the WhatsApp Cloud API integration for ContextCraft.

CONTEXT: We use Meta's WhatsApp Cloud API (free tier). Each business gets a unique webhook URL. We receive messages, run them through RAG, send responses. Unanswered queries are flagged.

TASK: Build backend/app/api/routes/whatsapp.py and backend/app/services/whatsapp_service.py completely.

FILE 1: backend/app/services/whatsapp_service.py

CLASS: WhatsAppService
  
  METHOD: async send_message(phone_number_id: str, to: str, message: str, access_token: str) -> bool
  - POST to https://graph.facebook.com/v18.0/{phone_number_id}/messages
  - Headers: Authorization: Bearer {access_token}
  - Body: {messaging_product: "whatsapp", to: to, type: "text", text: {body: message}}
  - Return True on success, False on failure
  - Handle long messages: split at 1024 chars, send as 2 messages
  
  METHOD: async send_template_message(phone_number_id, to, template_name, language_code, components) -> bool
  - For structured messages (weekly retrain notifications)
  
  METHOD: extract_message_data(payload: dict) -> dict | None
  - Parse the Meta webhook payload
  - Return {from_number, message_text, message_id, timestamp} or None if not a text message
  - Handle gracefully: voice messages, images, stickers (return None for non-text)

FILE 2: backend/app/api/routes/whatsapp.py

  GET /api/v1/webhook/whatsapp/{business_id}
  - Meta webhook verification
  - Check hub.mode == "subscribe"
  - Check hub.verify_token == WHATSAPP_VERIFY_TOKEN
  - Return hub.challenge as plain text integer
  - Return 403 if token mismatch

  POST /api/v1/webhook/whatsapp/{business_id}
  - Parse incoming message using WhatsAppService.extract_message_data()
  - If None (non-text): return 200 immediately (Meta requires fast response)
  - Load business from Supabase (get language, name, whatsapp phone_number_id, access_token)
  - Get last 4 messages for this customer from queries table (conversation history)
  - Call rag_engine.answer_query(business_id, text, language, history)
  - Send response via WhatsAppService.send_message()
  - Log to queries table: {business_id, channel, customer_identifier, query_text, response_text, was_answered, response_time_ms}
  - If was_answered=False: upsert to missed_queries (increment frequency if same query exists)
  - ALWAYS return {"status": "ok"} within 5 seconds (run heavy work in background task)

REQUIREMENTS:
- Use FastAPI BackgroundTasks for the processing (return 200 fast, process async)
- Signature verification: validate X-Hub-Signature-256 header on POST requests
- De-duplicate: ignore messages with same message_id (store last 100 message_ids in Redis or in-memory set)
- Log all webhook payloads in development mode
- Add proper error handling so a bug never causes Meta to disable the webhook

Generate both files completely.
```

---

## ✅ Phase 4 Completion Checklist
- [ ] GET webhook verification works with Meta dashboard
- [ ] POST webhook receives test message from Meta
- [ ] RAG query runs and response sent back via WhatsApp
- [ ] Query logged to `queries` table
- [ ] Unanswered queries logged to `missed_queries` table
- [ ] Background task pattern (200 returned < 1 second)
- [ ] Signature verification working
- [ ] Tested end-to-end: real WhatsApp → response in < 10s

---

---

# PHASE 5 — Website Widget

**Goal:** Embeddable JS chatbot widget + backend chat endpoint  
**Time estimate:** 2 hours  
**Owner:** Frontend/Backend dev

---

## 📋 PHASE 5 PROMPT (Backend — Chat API Endpoint)

```
You are a senior FastAPI engineer building the website widget chat endpoint for ContextCraft.

TASK: Build backend/app/api/routes/chat.py completely.

POST /api/v1/chat/{business_id}
- No auth required (public endpoint — customers use this)
- Rate limiting: max 30 requests per IP per minute (use a simple in-memory dict, reset hourly)
- Accept: {message: str, session_id: str, conversation_history: list[dict]}
- session_id: UUID generated client-side, persists in localStorage
- conversation_history: last 4 turns [{role: user/assistant, content: str}]
- Validate: message max 500 chars, not empty
- Load business from Supabase by business_id (cache for 5 mins to avoid DB hammering)
- Call rag_engine.answer_query()
- Log to queries table with channel="widget"
- If was_answered=False: log to missed_queries
- Return: {response: str, was_answered: bool, session_id: str}

GET /api/v1/chat/{business_id}/info  
- Public endpoint
- Returns: {business_name: str, language: str, greeting: str}
- greeting: first-message welcome text in business's language
- Used by widget to show business name + initial greeting

REQUIREMENTS:
- CORS must allow * origin (widget is embedded on customer's website)
- Add X-RateLimit-Remaining header to responses
- Business not found → 404 with {"error": "Chatbot not found"}
- Business inactive (is_active=false) → 503 with {"error": "Service temporarily unavailable"}
```

---

## 📋 PHASE 5 PROMPT (Frontend — widget.js)

```
You are a senior frontend engineer building an embeddable JavaScript chatbot widget for ContextCraft.

CONTEXT: Business owners paste one script tag on their website. The widget shows a floating chat bubble. When clicked, it opens a chat window. Messages go to POST /api/v1/chat/{business_id}.

TASK: Build widget/widget.js as a self-contained vanilla JavaScript file.

REQUIREMENTS:
1. INITIALIZATION: Read data-business-id from the script tag itself
2. INJECT CSS: All styles injected via JS (no external stylesheet)
3. UI ELEMENTS:
   - Floating button (bottom-right, 60px, brand gradient: #6366f1 → #8b5cf6)
   - Chat window (380px wide, 520px tall, shadow, border-radius: 16px)
   - Header: business name + "Powered by ContextCraft" + close button
   - Messages area: scrollable, user messages right-aligned (purple), bot left-aligned (gray)
   - Input: text field + send button, enter key triggers send
   - Typing indicator: 3 animated dots while waiting for response
4. FUNCTIONALITY:
   - On load: GET /api/v1/chat/{business_id}/info → show business name + greeting
   - session_id: generate UUID v4, store in sessionStorage
   - conversation_history: keep last 4 turns in memory
   - On send: POST to API, show typing indicator, display response
   - Error handling: show "Sorry, I'm unavailable right now" on network error
5. MOBILE RESPONSIVE: On screens < 480px, widget takes full width/height
6. ACCESSIBILITY: aria-labels, keyboard navigation, focus management

IMPORTANT: 
- Zero external dependencies (no jQuery, no React)
- Must not conflict with host page CSS (use shadow DOM or scoped class names with prefix "cc-")
- Must work on HTTP and HTTPS sites
- File size target: < 10KB minified

Generate the complete widget.js file.
```

---

## ✅ Phase 5 Completion Checklist
- [ ] `GET /chat/{id}/info` returns business name + greeting
- [ ] `POST /chat/{id}` returns RAG response
- [ ] Rate limiting working (30 req/min per IP)
- [ ] `widget.js` loads from script tag
- [ ] Chat bubble renders on test HTML page
- [ ] Messages send and receive correctly
- [ ] Typing indicator shows during API call
- [ ] Mobile responsive
- [ ] No CSS conflicts when injected into test pages

---

---

# PHASE 6 — Analytics Engine

**Goal:** Query logging, aggregation, dashboard data endpoints  
**Time estimate:** 2 hours  
**Owner:** Backend dev

---

## 📋 PHASE 6 PROMPT

```
You are a senior backend engineer building the analytics layer for ContextCraft.

CONTEXT: Every query is logged to the `queries` table. We need to aggregate this data weekly and expose it via API for the dashboard. The key insight: we want to show businesses exactly how much revenue they're losing overnight.

TASK: Build these files completely:

1. backend/app/services/analytics_service.py

CLASS: AnalyticsService

  METHOD: async get_weekly_summary(business_id: str, week_offset: int = 0) -> dict
  - week_offset=0 is current week, 1 is last week
  - Returns:
    {
      total_queries: int,
      answered_queries: int,
      missed_queries: int,
      answer_rate: float,
      peak_hour: int (0-23, hour with most queries),
      peak_hour_label: str ("8 PM - 9 PM"),
      overnight_missed: int (queries between 11PM and 6AM that weren't answered),
      estimated_missed_revenue: float (assume ₹500 per missed conversation),
      top_5_questions: list[str],
      missed_question_examples: list[str] (top 3 unanswered queries),
      queries_by_hour: list[{hour: int, count: int}] (24 items),
      queries_by_day: list[{date: str, count: int}] (7 items),
      channel_breakdown: {whatsapp: int, widget: int}
    }

  METHOD: async get_missed_queries(business_id: str, status: str = "pending") -> list[dict]
  - Return missed queries with frequency sorted desc
  - Include: {id, query_text, frequency, created_at}

  METHOD: async update_missed_query_answer(missed_query_id: str, answer: str) -> bool
  - Update missed_queries: set status="answered", owner_answer=answer
  - Re-ingest the Q&A pair into ChromaDB for this business
  - Return True on success

  METHOD: async get_realtime_stats(business_id: str) -> dict
  - Last 24 hours stats
  - {total_today: int, answered_today: int, active_conversations: int}

2. backend/app/api/routes/analytics.py

  GET /api/v1/analytics/{business_id}/weekly?week_offset=0
  - Auth required
  - Returns get_weekly_summary()

  GET /api/v1/analytics/{business_id}/missed-queries
  - Auth required, filter by ?status=pending
  - Returns list of missed queries

  POST /api/v1/analytics/{business_id}/missed-queries/{id}/answer
  - Auth required
  - Body: {answer: str}
  - Calls update_missed_query_answer, re-ingests the answer
  - Returns {success: true}

  GET /api/v1/analytics/{business_id}/realtime
  - Auth required
  - Returns last 24h stats

REQUIREMENTS:
- All Supabase queries must use .select() with specific columns (not *)
- Cache weekly summary for 1 hour (use functools.lru_cache with TTL wrapper)
- Revenue estimate: ₹500 per missed overnight conversation
- Supabase queries for analytics use date_trunc and aggregate functions via .rpc()

Generate both files completely.
```

---

## ✅ Phase 6 Completion Checklist
- [ ] Weekly summary endpoint returns correct data
- [ ] `queries_by_hour` has 24 data points (0-23)
- [ ] Overnight missed count calculated correctly (11PM–6AM)
- [ ] Missed queries list endpoint working
- [ ] Answer endpoint re-ingests Q&A into ChromaDB
- [ ] Real-time stats endpoint working
- [ ] Test with 100+ seeded queries

---

---

# PHASE 7 — Auto-Retrain Loop

**Goal:** Weekly cron job that messages owners about gaps + re-trains  
**Time estimate:** 1.5 hours  
**Owner:** Backend dev

---

## 📋 PHASE 7 PROMPT

```
You are a senior backend engineer building the auto-retrain system for ContextCraft.

CONTEXT: Every Monday at 9 AM, we analyze unanswered queries per business and WhatsApp the owner asking them to fill gaps. When they reply, we re-ingest their answers into ChromaDB. This is the self-improvement flywheel.

TASK: Build backend/app/services/retrain_service.py and the scheduler setup.

FILE 1: backend/app/services/retrain_service.py

CLASS: RetrainService

  METHOD: async run_weekly_retrain_for_all()
  - Get all active businesses from Supabase
  - For each business, call run_weekly_retrain(business)
  - Log summary: X businesses processed, Y messages sent

  METHOD: async run_weekly_retrain(business: dict)
  - Get pending missed_queries for business, grouped by frequency (top 5)
  - If < 3 missed queries: skip (no point interrupting the owner for minor issues)
  - Build a WhatsApp message (in business's language) like:
    
    "Hi! Your AI assistant couldn't answer [N] customer questions this week.
    
    ❓ "[question 1]"
    ❓ "[question 2]"
    ❓ "[question 3]"
    
    Reply with your answers (numbered 1, 2, 3) and I'll train your bot! 🤖"
  
  - Send via WhatsApp API to owner_phone
  - Store pending state: which queries we asked about (in a retrain_sessions table or as JSON in business record)

  METHOD: async handle_owner_reply(business_id: str, reply_text: str)
  - Parse numbered answers from owner's reply:
    "1. We close at 10PM\n2. Yes, we deliver\n3. COD available"
  - Match answers to the questions we asked about
  - For each matched Q&A pair:
    - Format as "Q: {question}\nA: {answer}"
    - Ingest into ChromaDB via embeddings_service.ingest_chunks()
    - Update missed_queries status to "answered"
  - Send confirmation: "✅ Your bot has been updated! It can now answer these questions."

FILE 2: Update backend/app/main.py to add APScheduler:

In the lifespan context manager, add:
- APScheduler AsyncIOScheduler
- Job: run_weekly_retrain_for_all() every Monday at 9:00 AM IST
- Also add: run_analytics_snapshot() every Sunday at 11:59 PM
  (computes weekly analytics_snapshots for all businesses)

REQUIREMENTS:
- APScheduler with asyncio support
- WhatsApp messages must be in business's language
- Owner reply parsing: handle messy replies (no numbers, partial answers)
- Never send retrain message if owner is on free tier AND has < 10 queries that week
- Idempotent: if run twice in one day, don't send duplicate messages

Generate both files completely.
```

---

## ✅ Phase 7 Completion Checklist
- [ ] APScheduler starts with FastAPI lifespan
- [ ] `run_weekly_retrain_for_all()` processes all businesses
- [ ] WhatsApp message sent to owner with top missed queries
- [ ] `handle_owner_reply()` parses numbered answers
- [ ] Q&A pairs re-ingested into ChromaDB
- [ ] Missed query status updated to "answered"
- [ ] Analytics snapshot job runs Sunday 11:59 PM IST

---

---

# PHASE 8 — React Frontend Dashboard

**Goal:** Complete 3-page React app: Onboarding wizard, Dashboard, Settings  
**Time estimate:** 4–5 hours  
**Owner:** Frontend dev

---

## 📋 PHASE 8 PROMPT (Part A — Setup & Onboarding Wizard)

```
You are a senior React frontend engineer building the ContextCraft dashboard.

CONTEXT: A React + Vite + Tailwind app. State via React Query. Three main pages: /onboard (5-step wizard), /dashboard/:business_id (analytics), /settings/:business_id (manage).

TASK: Build the onboarding wizard completely.

FILES TO CREATE:

1. frontend/src/lib/api.js
   - Axios instance with baseURL from import.meta.env.VITE_API_URL
   - Interceptor: add Authorization: Bearer {token} from localStorage
   - Interceptor: on 401, clear token + redirect to /login

2. frontend/src/pages/Onboarding.jsx - 5-STEP WIZARD:

   Step 1: "What does your business sell?" — text input + industry dropdown (retail/food/services/education/healthcare/other)
   Step 2: "What's your website URL?" — URL input with "Skip" button
   Step 3: "Upload your WhatsApp chat export" — file dropzone + instructions on how to export + "Skip" button
   Step 4: "Upload menus, price lists, or FAQs (PDF)" — multi-file upload + "Skip" button
   Step 5: "What language do your customers speak?" — card grid with flags: English 🇬🇧 / Hindi 🇮🇳 / Gujarati / Tamil / Telugu / Kannada

   On final submit:
   - Show a progress screen with animated steps:
     "🔍 Scanning your website..."
     "📚 Reading your documents..."
     "🧠 Training your AI..."
     "✅ Your chatbot is ready!"
   - POST to /api/v1/onboard with multipart form data
   - On success: redirect to /dashboard/{business_id}

DESIGN REQUIREMENTS:
- Indigo/violet gradient theme (matches widget)
- Progress bar showing step X/5 at top
- Each step transitions with slide animation
- Mobile-first responsive
- Tailwind only (no component library)

3. frontend/src/pages/Login.jsx and Register.jsx
   - Simple forms calling /api/v1/auth/login and /api/v1/auth/register
   - Store JWT in localStorage on success
   - Redirect to /dashboard on success

Generate all files completely with full Tailwind classes. No truncation.
```

---

## 📋 PHASE 8 PROMPT (Part B — Analytics Dashboard)

```
You are a senior React frontend engineer building the analytics dashboard for ContextCraft.

CONTEXT: After onboarding, business owners see their weekly analytics. The headline metric is "missed revenue" — how much money they're losing by not having 24/7 support.

TASK: Build frontend/src/pages/Dashboard.jsx completely.

LAYOUT (single page, no sidebar needed for hackathon):

HEADER ROW:
- Business name + "Your AI Chatbot" subtitle
- Week selector: "This Week" | "Last Week" arrows
- "View Chatbot" button → opens /preview/{business_id}

HERO METRICS (4 cards in a row):
- 🟢 "247 Questions Handled" (total_queries)
- 🔴 "43 Missed Queries" (missed_queries) — red card
- ⏰ "Peak Hours: 8PM–11PM" (peak_hour_label)
- 💸 "₹21,500 Missed Revenue" (estimated_missed_revenue) — highlighted in red

CHARTS ROW (2 columns):
- Left: Bar chart (Recharts BarChart) — Queries by Hour (24 bars, highlight peak)
- Right: Line chart — Queries by Day (last 7 days)

MISSED QUERIES SECTION:
- Title: "🚨 Questions Your Bot Couldn't Answer (Train It Now)"
- List of top missed queries with frequency badge
- Each row has: query text, frequency count, "Answer Now" button
- "Answer Now" → opens a modal with the question + text input for answer
- On submit: POST to /api/v1/analytics/{id}/missed-queries/{qid}/answer
- On success: show "✅ Bot updated! It will answer this from now on."

EMBED SECTION:
- Show the widget script tag in a code block (copy button)
- Show the WhatsApp webhook URL (copy button)
- "Deploy to WhatsApp" guide link

DATA FETCHING:
- Use React Query for all API calls
- useQuery(['weekly', businessId, weekOffset], () => api.get(...))
- Auto-refresh realtime stats every 30 seconds
- Show skeleton loaders while data loads

Generate the complete Dashboard.jsx with all Recharts imports and full Tailwind styling.
```

---

## ✅ Phase 8 Completion Checklist
- [ ] Login/Register pages working with JWT storage
- [ ] Onboarding wizard completes all 5 steps
- [ ] File upload (WhatsApp + PDF) working
- [ ] Progress animation during AI training
- [ ] Dashboard loads weekly data
- [ ] Bar chart (queries by hour) renders
- [ ] Line chart (queries by day) renders
- [ ] 4 hero metric cards showing correct numbers
- [ ] "Answer Now" modal updates bot
- [ ] Widget embed code copyable
- [ ] Mobile responsive on iPhone SE size

---

---

# PHASE 9 — Docker, Deployment & CI/CD

**Goal:** Production-ready Docker build, Railway deployment, GitHub Actions  
**Time estimate:** 1.5 hours  
**Owner:** DevOps/Lead dev

---

## 📋 PHASE 9 PROMPT

```
You are a senior DevOps engineer setting up deployment for ContextCraft.

CONTEXT: We're deploying to Railway (free tier for hackathon). Backend = FastAPI. Frontend = Vite static build served by the backend. ChromaDB is local/persistent. Supabase is external.

TASK: Build all deployment files completely.

1. backend/Dockerfile:
   - Base: python:3.11-slim
   - Install poetry, copy pyproject.toml, install deps (no dev deps)
   - Copy app code
   - CMD: uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 2

2. frontend/Dockerfile:
   - Multi-stage: node:20-alpine for build, nginx:alpine for serve
   - Stage 1: pnpm install + pnpm build
   - Stage 2: copy dist/ to /usr/share/nginx/html
   - Custom nginx.conf: try_files for SPA routing, proxy /api to backend

3. docker-compose.yml (production version):
   - backend service with env_file
   - frontend service (or serve from backend in hackathon mode)
   - Named volume for ChromaDB persistence

4. .github/workflows/deploy.yml:
   - Trigger: push to main branch
   - Jobs: test → build → deploy
   - Test: pytest backend/tests/ 
   - Deploy: railway up (using RAILWAY_TOKEN secret)

5. backend/tests/test_rag.py:
   - Test chunk_text() produces chunks of correct size
   - Test similarity_search() returns non-empty for known query
   - Test answer_query() returns was_answered=True for known question
   - Use pytest-asyncio and a test ChromaDB collection that's cleaned up after

6. railway.json:
   - Deploy backend on Railway
   - Set build command, start command, health check path

REQUIREMENTS:
- Production backend must not serve hot-reload
- Dockerfile must not copy .env (use Railway env vars)
- nginx must handle /api/* → proxy to backend (if serving frontend from same host)
- Health check: GET /health returns 200

Generate all files completely.
```

---

## ✅ Phase 9 Completion Checklist
- [ ] `docker-compose up` starts all services cleanly
- [ ] Backend health check passing in container
- [ ] Frontend builds and serves from nginx
- [ ] Railway deployment successful
- [ ] GitHub Actions CI passes (tests green)
- [ ] ChromaDB volume persists across container restart
- [ ] HTTPS working on Railway domain

---

---

# PHASE 10 — Demo Preparation & Polish

**Goal:** Pre-loaded demo businesses, pixel-perfect UI, hackathon presentation  
**Time estimate:** 3 hours  
**Owner:** Full team

---

## 📋 PHASE 10 PROMPT

```
You are helping prepare a hackathon demo for ContextCraft.

TASK: Create the following demo assets and seed data.

1. backend/scripts/seed_demo_data.py:
   Create 3 demo businesses with pre-loaded data:
   
   Business 1: "Sharma Sarees — Surat"
   - Industry: retail (textile)
   - Language: hi (Hindi)
   - Seed 50 realistic customer queries + responses about: prices, delivery, COD, sizes, returns
   - Seed 8 missed queries
   - Create analytics data showing 180 queries this week, peak 8-10 PM, ₹12,000 missed revenue
   
   Business 2: "Meghna's Kitchen — Koramangala"  
   - Industry: food
   - Language: en (English + some Kannada)
   - Seed restaurant FAQs: menu items, timing, delivery radius, Zomato vs direct order
   - 120 queries, 23 missed
   
   Business 3: "IIT Coaching Hub — Kota"
   - Industry: education
   - Language: hi
   - Seed coaching FAQs: fees, batches, faculty, hostel, admission process

   Each business should have realistic analytics_snapshots for last 4 weeks showing growth.

2. backend/scripts/generate_sample_whatsapp_export.py:
   Generate a realistic WhatsApp Business export .txt file for Meghna's Kitchen.
   100 messages, realistic timestamps, mix of customer questions and owner answers.
   Format must match real WhatsApp export format exactly.

3. DEMO SCRIPT (as markdown file: DEMO_SCRIPT.md):
   Write a judge-facing 5-minute demo walkthrough:
   - 30s: Problem statement (97% stat + show missed revenue screenshot)
   - 60s: Live onboarding with Meghna's Kitchen (upload the generated WhatsApp export)
   - 60s: Show chatbot answering questions via the widget
   - 60s: WhatsApp demo (send a message, show instant reply)
   - 60s: Analytics dashboard (missed revenue, peak hours, Answer Now)
   - 30s: Auto-retrain demo (show the Monday message flow)

4. frontend/src/pages/Landing.jsx:
   A beautiful landing page (shown before login) with:
   - Hero: "Deploy AI Customer Support in 60 Seconds" + CTA "Try Free"
   - 3 feature cards with icons
   - Social proof: "A textile wholesaler in Surat reduced response time from 4 hours to 4 minutes"
   - How it works: 3-step visual
   - Footer with ContextCraft branding

Generate all files completely.
```

---

## ✅ Phase 10 Completion Checklist
- [ ] 3 demo businesses seeded with realistic data
- [ ] Sample WhatsApp export file generated
- [ ] Analytics dashboard looks impressive with seeded data
- [ ] Landing page deployed
- [ ] Demo script rehearsed (5 mins timed)
- [ ] All API keys in Railway env vars (not in code)
- [ ] Error states tested (bad URL, no WhatsApp, empty PDF)
- [ ] Fallback: if live demo fails, have screen recording ready

---

---

# API REFERENCE

## Authentication
All protected endpoints require: `Authorization: Bearer <jwt_token>`

## Endpoints Summary

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | /api/v1/auth/register | ❌ | Create account |
| POST | /api/v1/auth/login | ❌ | Get JWT token |
| GET | /api/v1/auth/me | ✅ | Current user |
| POST | /api/v1/onboard | ✅ | Onboard new business |
| GET | /api/v1/onboard/{id}/status | ✅ | Knowledge source status |
| GET | /api/v1/chat/{id}/info | ❌ | Widget business info |
| POST | /api/v1/chat/{id} | ❌ | Widget chat query |
| GET | /api/v1/webhook/whatsapp/{id} | ❌ | Meta verification |
| POST | /api/v1/webhook/whatsapp/{id} | ❌ | Incoming WhatsApp |
| GET | /api/v1/analytics/{id}/weekly | ✅ | Weekly summary |
| GET | /api/v1/analytics/{id}/missed-queries | ✅ | Missed queries list |
| POST | /api/v1/analytics/{id}/missed-queries/{qid}/answer | ✅ | Answer + retrain |
| GET | /api/v1/analytics/{id}/realtime | ✅ | Live 24h stats |
| GET | /health | ❌ | Health check |

---

# ENVIRONMENT VARIABLES REFERENCE

| Variable | Description | Where to get |
|----------|-------------|--------------|
| `ANTHROPIC_API_KEY` | Claude API key | console.anthropic.com |
| `OPENAI_API_KEY` | OpenAI embeddings key | platform.openai.com |
| `SUPABASE_URL` | Supabase project URL | supabase.com dashboard |
| `SUPABASE_KEY` | Supabase anon key | supabase.com → Settings → API |
| `SUPABASE_SERVICE_KEY` | Supabase service role key | supabase.com → Settings → API |
| `WHATSAPP_VERIFY_TOKEN` | Any random string | You define this |
| `WHATSAPP_APP_SECRET` | Meta app secret | Meta developer dashboard |
| `WHATSAPP_PHONE_NUMBER_ID` | Test phone number ID | Meta developer dashboard |
| `SECRET_KEY` | 32+ char JWT signing key | Generate: `openssl rand -hex 32` |
| `ENVIRONMENT` | `development` or `production` | — |
| `BASE_URL` | Your deployed URL | Railway dashboard |
| `CHROMA_DB_PATH` | Local ChromaDB storage path | Default: `./chroma_db` |

---

# TROUBLESHOOTING GUIDE

## Common Issues

### ChromaDB collection not found
```python
# Symptom: KeyError or collection not found on similarity_search
# Fix: Always handle with try/except in similarity_search
try:
    results = collection.query(...)
except Exception:
    return []  # No data ingested yet for this business
```

### WhatsApp webhook 403
```
Symptom: Meta shows "Webhook verification failed"
Fix checklist:
1. Check WHATSAPP_VERIFY_TOKEN matches exactly (no spaces)
2. Endpoint must return hub.challenge as plain int (not JSON)
3. Must be HTTPS — use ngrok for local dev
4. Check FastAPI is returning text/plain, not application/json
```

### Meta webhook timeout
```
Symptom: Meta disables webhook after "timeout"
Fix: Return 200 IMMEDIATELY, process in BackgroundTask
@app.post("/webhook/whatsapp/{id}")
async def webhook(id, payload, background_tasks: BackgroundTasks):
    background_tasks.add_task(process_message, id, payload)
    return {"status": "ok"}  # Return IMMEDIATELY
```

### Embeddings rate limit
```
Symptom: openai.RateLimitError during large ingestion
Fix: Batch embedding calls with asyncio.sleep(0.1) between batches
```

### Supabase RLS blocking queries
```
Symptom: Empty results from Supabase even though data exists
Fix: Use SUPABASE_SERVICE_KEY (not anon key) in backend
The service key bypasses RLS — safe for server-side use
```

---

# PROGRESS REPORT TEMPLATE

Use this template after completing each phase and at end of each work session.

---

## 📊 ContextCraft Build Progress Report

**Date:** [DATE]  
**Session Duration:** [X hours]  
**Reporter:** [Name/Role]

---

### ✅ Phases Completed

| Phase | Name | Status | Notes |
|-------|------|--------|-------|
| 0 | Project Scaffold | ⬜/🟡/✅ | |
| 1 | Database & Auth | ⬜/🟡/✅ | |
| 2 | RAG Engine | ⬜/🟡/✅ | |
| 3 | Onboarding Pipeline | ⬜/🟡/✅ | |
| 4 | WhatsApp Integration | ⬜/🟡/✅ | |
| 5 | Website Widget | ⬜/🟡/✅ | |
| 6 | Analytics Engine | ⬜/🟡/✅ | |
| 7 | Auto-Retrain Loop | ⬜/🟡/✅ | |
| 8 | React Dashboard | ⬜/🟡/✅ | |
| 9 | Deployment | ⬜/🟡/✅ | |
| 10 | Demo Prep | ⬜/🟡/✅ | |

Legend: ⬜ Not started | 🟡 In progress | ✅ Complete

---

### 🐛 Blockers / Issues

| Issue | Phase | Severity | Status |
|-------|-------|----------|--------|
| | | High/Med/Low | Open/Resolved |

---

### 📁 Files Created This Session

```
List every file created/modified
```

---

### 🧪 Tests Passing
```
[ ] GET /health → 200
[ ] POST /auth/register → 201
[ ] POST /onboard → 200, returns business_id
[ ] POST /chat/{id} → 200, returns answer
[ ] GET /webhook/whatsapp/{id} → 200 with hub.challenge
[ ] GET /analytics/{id}/weekly → 200, correct structure
[ ] Widget.js loads on test HTML page
[ ] End-to-end: WhatsApp → RAG → Response in < 10s
```

---

### 📈 Metrics
- Lines of code written: ~___
- API endpoints working: ___ / 14
- Test coverage: ____%
- End-to-end latency (WhatsApp → response): ___ms

---

### 🔜 Next Session Plan
1. 
2. 
3. 

---

### ⏱️ Time Estimates Remaining

| Phase | Estimated Hours Remaining |
|-------|--------------------------|
| | |

**Total remaining:** ___ hours  
**Target demo-ready by:** [DATE/TIME]

---

*Report auto-generated at end of session / phase completion*

---

---

## HACKATHON DAY TIMELINE

```
Day 1 — Morning (9 AM – 1 PM)
├── Phase 0: Scaffold (30 min)
├── Phase 1: Supabase schema + auth (45 min)
├── Phase 2: RAG engine Part A (1.5 hrs)
└── Phase 2: RAG engine Part B (1 hr)

Day 1 — Afternoon (2 PM – 7 PM)
├── Phase 3: Onboarding pipeline (2 hrs)
├── Phase 4: WhatsApp integration (2 hrs)
└── Test end-to-end RAG → WhatsApp (1 hr)

Day 2 — Morning (9 AM – 1 PM)
├── Phase 5: Widget (2 hrs)
├── Phase 6: Analytics (2 hrs)
└── Phase 8: Dashboard Part A (1 hr)

Day 2 — Afternoon (2 PM – 6 PM)
├── Phase 8: Dashboard Part B (2 hrs)
├── Phase 10: Seed data + demo prep (2 hrs)
└── Phase 9: Deploy to Railway (1 hr)

Day 2 — Evening (6 PM – 9 PM)
└── Rehearse demo, fix last bugs, prepare slides
```

---

*ContextCraft Build Guide v1.0 — Built for the win.*
