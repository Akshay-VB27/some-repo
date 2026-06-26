# ContextCraft — API Configuration Guide

This guide details the step-by-step procedure to generate the API keys and credentials required to configure and run the ContextCraft platform.

---

## 🟢 1. Google Gemini API Key (100% Free Tier - Recommended)
Google Gemini is integrated natively into the codebase as a free fallback. It replaces OpenAI (for embeddings) and Anthropic (for Claude chat completions).

1. Go to the **[Google AI Studio](https://aistudio.google.com/)**.
2. Sign in with your Google Account.
3. Click the **Get API Key** button in the top-left sidebar.
4. Click **Create API Key** and choose whether to attach it to an existing Google Cloud project or a new one.
5. Copy the generated API key.
6. Add it to your `.env` file:
   ```env
   GEMINI_API_KEY=your_gemini_api_key_here
   ```
*Note: Under the free tier, the rate limits are 15 Requests Per Minute (RPM) and 1 million tokens per day for the `gemini-1.5-flash` model, which is more than enough for testing and local demonstrations.*

---

## 🔵 2. OpenAI API Key (For Vector Embeddings)
OpenAI is used to generate 1536-dimensional semantic embeddings via the `text-embedding-3-small` model.

1. Go to the **[OpenAI Developer Platform](https://platform.openai.com/)**.
2. Sign up or log in.
3. Go to **Settings > Billing** and pre-fund your account (minimum $5 credit) to enable API queries.
4. Click on **API Keys** in the left-hand navigation panel.
5. Click **Create new secret key**.
6. Provide a name (e.g., `ContextCraft`), copy the key immediately (starts with `sk-...`), and save it securely.
7. Add it to your `.env` file:
   ```env
   OPENAI_API_KEY=your_openai_api_key_here
   ```

---

## 🟠 3. Anthropic API Key (For Claude LLM Reasoning)
Anthropic's Claude is used as the core LLM engine to formulate grounded context answers and flag information gaps.

1. Go to the **[Anthropic Console](https://console.anthropic.com/)**.
2. Sign up or log in.
3. Go to **Billing** and pre-fund your account (minimum $5 credit) to enable API requests.
4. Click on **API Keys** in the navigation panel.
5. Click **Create Key**, name it (e.g., `ContextCraft`), and click **Create**.
6. Copy the generated key (starts with `sk-ant-...`) and save it.
7. Add it to your `.env` file:
   ```env
   ANTHROPIC_API_KEY=your_anthropic_api_key_here
   ```

---

## 🟣 4. Meta WhatsApp Cloud API Credentials (Optional)
This links your local webhook handlers to a live WhatsApp Business number.

### Step A: Register as a Meta Developer
1. Go to the **[Meta for Developers Portal](https://developers.facebook.com/)** and log in with your Facebook credentials.
2. Click **Get Started** in the top right to verify your developer status, then go to **My Apps > Create App**.
3. Select **Other > Next > Business** as the app type. Complete the naming prompts.

### Step B: Setup WhatsApp Cloud API
1. In the App Dashboard page, scroll down to the products list and click **Set up** under **WhatsApp**.
2. Accept the terms. Meta will provision a temporary sandbox phone number.

### Step C: Capture Credentials
In the left sidebar, click **WhatsApp > API Setup** to get:
- **Temporary Access Token**: Copy this token (expires in 24 hours). *For production, navigate to your Meta Business Suite System Users page and generate a permanent token.*
- **Phone Number ID**: A numeric identifier. Add to `.env` as `WHATSAPP_PHONE_NUMBER_ID`.
- **WhatsApp Business Account ID**: A numeric identifier. Add to `.env` as `WHATSAPP_BUSINESS_ACCOUNT_ID`.

### Step D: Set Webhook Callbacks
1. In the developer portal, go to **WhatsApp > Configuration**.
2. Click **Edit** next to Webhooks.
3. **Callback URL**: Enter your secure backend callback path:
   `https://your-server-domain.com/api/v1/webhooks/whatsapp/<business_id>`
   *(Note: Localhost urls are not supported. Use tools like `ngrok` or `localtunnel` to expose your local `http://localhost:8000` port to an HTTPS link).*
4. **Verify Token**: Type a custom random string (e.g., `my-secure-token-123`). This must match `WHATSAPP_VERIFY_TOKEN` in your `.env`.
5. Under Webhook Fields, subscribe to **messages** to receive user query events.
