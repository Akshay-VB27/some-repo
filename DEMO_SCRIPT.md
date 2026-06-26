# ContextCraft — Live Walkthrough & Demo Script

Welcome to the **ContextCraft** B2B SaaS interactive demonstration. This guide provides step-by-step instructions to set up, seed, and walkthrough the entire application flow, showcasing the 60-second merchant onboarding wizard, dashboard analytics, RAG engine, missed query training loop, and embeddable chat widget.

---

## 🛠️ Phase 1: Setup & Database Seeding

To run this demo locally, you can use the production-ready Docker Compose stack or run it standalone using SQLite.

### Option A: Running with Docker Compose (Recommended)
This starts PostgreSQL (with pgvector), Redis, the FastAPI backend, and the React/Vite frontend.

1. Ensure Docker is running.
2. In the `AgentCraft` root directory, execute:
   ```bash
   docker compose up --build
   ```
3. Run the database seed script inside the running backend container:
   ```bash
   docker compose exec backend python scripts/seed_demo_data.py
   ```

### Option B: Standalone Run (SQLite + Local Dev)
If you prefer running without Docker:

1. **Start Backend**:
   - Navigate to `backend/`
   - Install dependencies: `pip install -r requirements.txt` (or use virtualenv)
   - Start database seeding (creates `dev.db` SQLite database with rich mock history):
     ```powershell
     $env:DATABASE_URL="sqlite+aiosqlite:///dev.db"; python scripts/seed_demo_data.py
     ```
   - Start the FastAPI dev server:
     ```powershell
     $env:DATABASE_URL="sqlite+aiosqlite:///dev.db"; uvicorn app.main:create_app --host 127.0.0.1 --port 8000 --factory --reload
     ```

2. **Start Frontend**:
   - Navigate to `frontend/`
   - Install dependencies: `npm install`
   - Start Vite dev server:
     ```bash
     npm run dev
     ```

---

## 🚀 Phase 2: Step-by-Step Walkthrough Script

### Step 1: Landing Page & Positioning
*   **Action**: Open `http://localhost:5173/` in your browser.
*   **Visual Highlights**: Notice the sleek indigo dark-mode theme, glassmorphism card layouts, and premium hero section.
*   **Talking Point**: *"ContextCraft is a zero-code AI customer agent platform for local businesses (such as Surat saree shops, coaching centers, or cloud kitchens). It allows business owners to train custom AI agents on their existing WhatsApp chats, PDFs, and website FAQs, and deploy them to WhatsApp or web chat widgets in under 60 seconds."*

### Step 2: Sign In with Demo Account
*   **Action**: Click **Get Started** or **Sign In**.
*   **Credentials**: Use the pre-seeded account:
    *   **Email**: `demo@contextcraft.ai`
    *   **Password**: `password123`
*   **Talking Point**: *"Once the merchant signs in, they are taken to their dashboard. Since we have pre-seeded data, we can immediately view performance metrics for different businesses."*

### Step 3: The 60-Second Onboarding Wizard
Let's simulate onboarding a brand new retail merchant.
*   **Action**: Click **Add Business** or go to the onboarding flow (`/onboarding`).
*   **Onboarding Setup**:
    1.  **Step 1 (Basic Details)**: Enter Business Name: `Surat Sarees`, Select Industry: `Retail & Wholesale`, Primary Language: `Hindi (हिंदी)`.
    2.  **Step 2 (Website Integration)**: Enter `https://suratsarees.com` (optional web scraping crawl).
    3.  **Step 3 (WhatsApp Export Import)**: Drag and drop the generated `whatsapp_export_demo.txt` file (found in the root folder of this project).
    4.  **Step 4 (PDF Catalogue Upload)**: Upload any product catalog or refund policies PDF.
*   **Action**: Click **Finish & Train Agent**.
*   **Visual Highlights**: Watch the interactive, simulated AI training progress bar update live:
    *   `🔍 Scanning website...`
    *   `📚 Reading documents...`
    *   `💬 Analyzing WhatsApp conversations...`
    *   `🧠 Training your custom Claude agent...`
    *   `✅ Syncing embeddings database...`
*   **Talking Point**: *"By parsing raw WhatsApp chat exports, ContextCraft learns how the merchant historically interacts with customers—automatically aligning tone, answers, and FAQs without manual programming."*

### Step 4: Explore the Merchant Dashboard & Analytics
*   **Action**: Select the **Surat Sarees** business from the dashboard dropdown.
*   **Visual Highlights**:
    *   **Real-time Cards**: See `Total Queries Today`, `Answered Queries`, and `Active Conversations`.
    *   **Interactive Trend Charts**: Observe query volume by hour (peak traffic indicators) and day of the week, powered by `recharts`.
    *   **Estimated Missed Revenue**: Highlight the metric card showing estimated lost revenue (e.g., `₹2,000` or `₹3,500` lost this week).
*   **Talking Point**: *"ContextCraft highlights the exact dollar amount of business lost because the AI agent encountered a question it was not trained to answer, turning chat logs into a clear ROI metric."*

### Step 5: The Missed Query Retrain Loop
How do merchants improve their chatbot over time? Through our closed-loop training feature.
*   **Action**: Click on the **Missed Queries** tab in the dashboard.
*   **Highlight**: Find a pending question, such as *"Do you sell designer lehengas?"* (which has a high frequency count of 3).
*   **Resolution Action**:
    1.  Click **Answer** on the row.
    2.  Type: *"We do not sell lehengas directly, but we partner with 'Surat Bridal Hub' next door. Mention our shop for a 10% discount!"*
    3.  Click **Save & Update Agent**.
*   **Talking Point**: *"Instead of asking merchants to write system prompts or edit complex files, we allow them to directly answer unresolved questions. The moment they click Save, ContextCraft embeds this answer, injects it back into the RAG vector database, and the chatbot is instantly updated. The gap is resolved forever."*

### Step 6: Embeddable Public Chat Widget
*   **Action**: Navigate to the **Widget Integration** section of the dashboard to copy the widget JS snippet, or interact with the floating bubble chat widget at the bottom right.
*   **Test Queries**:
    1.  *Ask*: *"What is your return policy?"*
        *   *Expected Response*: *"We support a 7-day hassle-free return policy. The item must be unused with tags intact."* (Pulled directly from seeded RAG data).
    2.  *Ask the newly resolved question*: *"Do you sell designer lehengas?"*
        *   *Expected Response*: *"We do not sell lehengas directly, but we partner with 'Surat Bridal Hub' next door. Mention our shop for a 10% discount!"* (Confirming the RAG retraining loop worked!).
    3.  *Ask an out-of-scope question*: *"Who won the 2024 Cricket World Cup?"*
        *   *Expected Response*: Fallback response escalation prompt indicating the owner has been notified (which creates a new pending item in the Missed Queries tab).

---

## ⚡ Background Loops & Automated Features
During the presentation, mention these built-in autonomous services operating in the background:
1.  **JWT Verification**: Fully secure sessions and business-scoping so merchants can only access their own business statistics and widgets.
2.  **Weekly Snapshot Cron Job**: A scheduled task that runs every Sunday at 11:59 PM, aggregating logs to compute average query volume, peak hours, and missed revenue stats.
3.  **Meta WhatsApp Webhooks**: Full API handler ready to receive incoming messages, match context using similarity search, respond in less than 300ms, and queue background tasks for analytics logging.
