# ContextCraft

[![Build Status](https://img.shields.io/github/actions/workflow/status/Bhagat2678/AgentCraft/ci.yml?branch=main&style=flat-square)](https://github.com/Bhagat2678/AgentCraft/actions)
[![License](https://img.shields.io/github/license/Bhagat2678/AgentCraft?color=blue&style=flat-square)](./LICENSE)
[![Release Version](https://img.shields.io/github/v/release/Bhagat2678/AgentCraft?color=orange&style=flat-square)](https://github.com/Bhagat2678/AgentCraft/releases)
[![Language](https://img.shields.io/github/languages/top/Bhagat2678/AgentCraft?color=yellow&style=flat-square)](https://github.com/Bhagat2678/AgentCraft)
[![Stars](https://img.shields.io/github/stars/Bhagat2678/AgentCraft?style=flat-square)](https://github.com/Bhagat2678/AgentCraft/stargazers)

ContextCraft is a production-grade B2B AI SaaS platform that enables non-technical Indian Small and Medium Businesses (SMBs) to deploy custom-trained AI customer support chatbots to WhatsApp and website widgets in under 60 seconds. By uploading historic WhatsApp conversation exports (.txt), website URLs, or catalog PDFs, the platform automatically trains a localized RAG agent that understands merchant-specific pricing, services, and policies.

---

## 📖 Table of Contents

1. [Features](#-features)
2. [Demo](#-demo)
3. [Tech Stack](#-tech-stack)
4. [Prerequisites](#-prerequisites)
5. [Installation](#-installation)
6. [Configuration](#-configuration)
7. [Usage](#-usage)
8. [API Reference](#-api-reference)
9. [Project Structure](#-project-structure)
10. [Running Tests](#-running-tests)
11. [Roadmap](#-roadmap)
12. [Contributing](#-contributing)
13. [License](#-license)
14. [Acknowledgments](#-acknowledgments)
15. [Contact](#-contact)

---

## ✨ Features

- **⚡ 60-Second Onboarding Wizard**: Merchants select their industry, input basic details, scrape websites, or drag-and-drop historic WhatsApp logs to train their agent.
- **💬 Multi-Channel Deployment**: Instantly deploy chatbots to the Meta WhatsApp Cloud API and floating web widgets with clean JS insertion snippets.
- **🧠 Localized RAG Retrieval**: Combines pgvector cosine similarity search (OpenAI Embeddings) and Anthropic Claude for highly context-aware, localized multilingual customer support.
- **📊 Interactive Dashboard**: Full-featured merchant dashboard showing real-time query metrics, hourly traffic patterns, and day-of-week trends.
- **💸 Lost Revenue Estimator**: Calculates estimated potential revenue missed due to query gap escalations, providing a clear ROI indicator.
- **🔄 Closed-Loop Training**: Surfaces unresolved queries as "Missed Queries" in the dashboard. Merchant answers automatically trigger immediate RAG retraining.
- **⏳ Background Schedulers**: Integrated `APScheduler` loops for weekly training optimization and database snapshotting.

---

## 🎥 Demo

### 60-Second Onboarding & Training Loader
*(Placeholder for Onboarding GIF / Interface Screenshot)*
![Onboarding Loader](https://via.placeholder.com/800x450.png?text=ContextCraft+Onboarding+Wizard)

### Interactive Merchant Dashboard
*(Placeholder for Dashboard GIF / Interface Screenshot)*
![Dashboard Analytics](https://via.placeholder.com/800x450.png?text=ContextCraft+Analytics+Dashboard)

---

## 🛠️ Tech Stack

### Backend
- **Core Framework**: FastAPI (v0.110+) (Async-first API layers)
- **Database ORM**: SQLAlchemy (v2.0+) & Alembic
- **Vector Database**: PostgreSQL with `pgvector` extension
- **Caching & Sessions**: Redis (v7.0+) (Rate-limiting and session store)
- **Task Scheduling**: APScheduler (v3.10+) (WeeklySnapshots, AutoRetrain)

### Frontend
- **Framework**: React (v18+) with TypeScript & Vite
- **Styling**: TailwindCSS (Modern, dark-mode glassmorphic aesthetics)
- **State & Queries**: Zustand & React Query
- **Charts**: Recharts (Dynamic vector graph renderings)

---

## 📋 Prerequisites

To run this project locally, ensure you have the following installed:
- **Docker** (v24.0.0+) and **Docker Compose** (v2.20.0+)
- **Python** (v3.11+) & **NodeJS** (v20+) (for standalone/local dev setup)
- **API Keys**:
  - OpenAI API Key (For `text-embedding-3-small` vector generation)
  - Anthropic API Key (For `claude-3-5-sonnet` chat generations)
  - Meta WhatsApp Business API credentials (optional, for WhatsApp channel)

---

## 🚀 Installation

Follow these steps to set up and run ContextCraft on your system:

### 1. Clone the Repository
```bash
git clone https://github.com/Bhagat2678/AgentCraft.git
cd AgentCraft
```

### 2. Configure Environment Variables
Copy the template configuration file and update it with your API credentials:
```bash
cp backend/.env.example backend/.env
```
Open `backend/.env` and insert your `OPENAI_API_KEY` and `ANTHROPIC_API_KEY`.

### 3. Run with Docker Compose (Recommended)
Build and spin up the complete multi-container environment (PostgreSQL, Redis, FastAPI, React):
```bash
docker compose up -d --build
```
This launches:
- **React Frontend**: [http://localhost:5173](http://localhost:5173)
- **FastAPI Backend**: [http://localhost:8000](http://localhost:8000)
- **Interactive OpenAPI Documentation**: [http://localhost:8000/docs](http://localhost:8000/docs)

### 4. Seed Mock Data for Demonstration
Seed default merchant accounts (`demo@contextcraft.ai` / `password123`) and historical statistics:
```bash
docker compose exec backend python scripts/seed_demo_data.py
```

---

## ⚙️ Configuration

<details>
<summary><b>Click to expand Environment Variables Reference Table</b></summary>

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `APP_ENV` | Application environment (development, production, testing) | `development` | Yes |
| `DATABASE_URL` | Async Connection string for PostgreSQL / SQLite | `postgresql+asyncpg://...` | Yes |
| `REDIS_URL` | Connection URL for Redis session state caching | `redis://localhost:6379/0` | Yes |
| `JWT_SECRET_KEY` | Symmetric encryption key for authentication JWTs | `change-this-to-random` | Yes |
| `OPENAI_API_KEY` | API Key for embedding generations | `sk-...` | Yes |
| `ANTHROPIC_API_KEY` | API Key for Claude LLM reasoning | `sk-ant-...` | Yes |
| `WHATSAPP_VERIFY_TOKEN` | Verification token configured in Meta Developers Webhook | `your-webhook-token` | No |
| `WHATSAPP_API_TOKEN` | System user token for WhatsApp send messages | `your-api-token` | No |
| `WHATSAPP_PHONE_NUMBER_ID` | Meta Business phone number identification ID | `your-phone-id` | No |
| `RAG_SIMILARITY_THRESHOLD` | Cosine similarity cut-off filter score for RAG context | `0.72` | Yes |

</details>

---

## 📖 Usage

### Running Locally without Docker (Standalone)
If running services natively on your local system:

1. **Activate Backend Server**:
   ```bash
   cd backend
   pip install -r pyproject.toml
   $env:DATABASE_URL="sqlite+aiosqlite:///dev.db"; python scripts/seed_demo_data.py
   $env:DATABASE_URL="sqlite+aiosqlite:///dev.db"; uvicorn app.main:create_app --factory --reload
   ```
2. **Launch Frontend Webpack**:
   ```bash
   cd frontend
   npm install
   npm run dev
   ```

---

## 🔗 API Reference

ContextCraft exposes API endpoints grouped by operational context. A brief overview:

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| `POST` | `/api/v1/auth/register` | Register a new merchant user | No |
| `POST` | `/api/v1/auth/login` | Authenticate merchant and issue JWTs | No |
| `POST` | `/api/v1/onboarding/onboard` | Trigger onboarding ingestion (WhatsApp + PDF) | Yes |
| `GET` | `/api/v1/chat/{business_id}/info` | Get public widget greeting header configurations | No |
| `POST` | `/api/v1/chat/{business_id}` | Send message to public web widget (Rate Limited) | No |
| `POST` | `/api/v1/webhooks/whatsapp/{business_id}` | Handle incoming Meta WhatsApp payload hooks | No |
| `GET` | `/api/v1/analytics/{business_id}/weekly` | Retrieve historical dashboard graphs metadata | Yes |
| `POST` | `/api/v1/analytics/{business_id}/missed-queries/{id}/answer` | Resolve a missed query and trigger RAG update | Yes |

---

## 📁 Project Structure

```text
AgentCraft/
├── backend/
│   ├── app/
│   │   ├── db/                 # DB base class, connection session factories
│   │   ├── middleware/         # Sliding-window rate limiters, request IDs, CORS
│   │   ├── models/             # SQLAlchemy schemas (User, Business, Query, Chunk)
│   │   ├── routers/            # Auth, Webhooks, Widget Chat, Analytics endpoints
│   │   ├── services/           # Embeddings, RAG engine, Scrapers, Snapshots
│   │   └── utils/              # Password hashing wrappers, PDF/TXT parsers
│   ├── scripts/                # Seeding scripts, schema init SQLs
│   ├── tests/                  # Integration and unit tests (Pytest)
│   └── Dockerfile              # Production-optimized multi-stage Dockerfile
├── frontend/
│   ├── src/
│   │   ├── api/                # Axios instances, endpoints integration
│   │   ├── pages/              # Landing, Onboarding, Login, Dashboard SPA views
│   │   └── App.tsx             # Route configurations
│   ├── public/                 # Embedded HTML/JS widget bubble client assets
│   └── Dockerfile              # Vite Production Nginx container configuration
├── docker-compose.yml          # Local multi-service infrastructure descriptor
├── Makefile                    # Developer task short-cut targets
└── railway.toml                # Production deployment settings
```

---

## 🧪 Running Tests

Ensure all components are integrated and operational by executing the test suites:

### Running Backend Unit & Integration Tests
```bash
cd backend
python -m pytest
```
*Note: Standalone test configurations leverage an in-memory or file-based SQLite database for fast execution isolated from the production environment.*

### Generating Coverage Reports
```bash
cd backend
pytest --cov=app tests/
```

---

## 🗺️ Roadmap

- [x] Phase 1: Authentication and Business ORM models mapping
- [x] Phase 2: File ingestion parsing, chunking, and similarity RAG engines
- [x] Phase 3: Dynamic Multi-step merchant onboarding setup wizard
- [x] Phase 4: Meta WhatsApp webhook integrations and auto-response pipelines
- [x] Phase 5: Embeddable JS Widget bubble Client configurations
- [x] Phase 6: Interactive Dashboard graphs and Lost Revenue calculation analytics
- [x] Phase 7: Automated retraining schedules and backup snapshotting
- [ ] Phase 11: Direct support for native Voice-to-Text / Audio messages (Hindi/regional languages)
- [ ] Phase 12: Instagram and Facebook Messenger integration channels

---

## 🤝 Contributing

We welcome contributions from the open-source community. To contribute:
1. **Fork** the repository on GitHub.
2. **Branch** off your feature line (`git checkout -b feature/NewFeature`).
3. **Commit** your formatted changes (`git commit -m 'Add new capability'`).
4. **Push** your branch (`git push origin feature/NewFeature`).
5. **Open a Pull Request** describing your additions.

Please review our [CONTRIBUTING.md](./docs/CONTRIBUTING.md) for style guards and review guidelines.

---

## 📄 License

Distributed under the MIT License. See [LICENSE](./LICENSE) for details.

---

## 🎓 Acknowledgments

- **Anthropic & OpenAI** for Claude Sonnet & Embedding LLM models.
- **pgvector team** for making high-performance vector operations natively accessible in PostgreSQL.
- **Recharts** for facilitating responsive dashboard visual charts.

---

## ✉️ Contact & Support

- **Maintainer**: Bhagat (`https://github.com/Bhagat2678`)
- **Project URL**: [https://github.com/Bhagat2678/AgentCraft](https://github.com/Bhagat2678/AgentCraft)
- **Issue Tracker**: [Open an issue on GitHub](https://github.com/Bhagat2678/AgentCraft/issues)
