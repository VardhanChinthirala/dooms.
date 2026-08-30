<p align="center">
  <img src="assets/images/dooms_banner.png" alt="dooms. logo" width="360" />
</p>

# dooms. // Autonomous Behavioral Finance Architecture for Indian Gen Z

```
       __                             
  ____/ /___  ____  ____ ___   _____  
 / __  / __ \/ __ \/ __ `__ \ / ___/  
/ /_/ / /_/ / /_/ / / / / / /(__  )   
\__,_/\____/\____/_/ /_/ /_//____/ .  
```

> **dooms.** is a production-grade personal finance application specifically architected for Indian Gen Z users, hijacking the psychological reality of "doom spending" to redirect capital into an autonomous safety cushion (**The Fund of Freedom** and **The Side-Hustle Launchpad**).

---

## 📸 Product Screenshots

| 01. Safe-to-Spend Dial & Intercept | 02. CHIEF AI CFO Venture Strategy | 03. Net Worth & Growth Timeline | 04. LOCK Vault & BOM Checklist |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05-control-hub-safe-dial.jpeg" width="220" /> | <img src="docs/screenshots/07-chief-ai-strategy-response.jpeg" width="220" /> | <img src="docs/screenshots/09-grow-net-worth-timeline.jpeg" width="220" /> | <img src="docs/screenshots/11-lock-vault-bom-checklist.jpeg" width="220" /> |

> 📂 **View the complete 12-screen visual showcase in [`docs/screenshots/`](docs/screenshots/)**.

---

## 📦 Download Pre-Built Release APK

Download the latest production release build directly from the repository's **Releases** tab:

👉 **[Download Latest APK from GitHub Releases](https://github.com/VardhanChinthirala/dooms_app/releases/latest)**  
👉 **[Read the Full Release Distribution Guide](docs/RELEASES.md)**

---

## 🏛️ System Architecture & 3-Tier AI Chain

For detailed system topology, Mermaid sequence diagrams, and directory hierarchies, refer to [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

```mermaid
flowchart LR
    Client["📱 Flutter Client\n(120Hz Brutalist Canvas)"]
    Edge["⚡ Supabase Edge Function\n(/chief)"]
    T1["🧠 Tier 1: gemini-3.7-flash"]
    T2["🧠 Tier 2: gemini-3.6-flash"]
    T3["🧠 Tier 3: gemini-3.5-flash"]
    Offline["🛡️ Local Heuristic Engine"]
    DB[("🗄️ Supabase Postgres + RLS")]

    Client --> Edge
    Edge --> T1
    T1 -. "Failover" .-> T2
    T2 -. "Failover" .-> T3
    Edge -. "Outage fallback" .-> Offline
    Client --> DB
```

---

## 🎨 Visual Theme, Aesthetic Tokens & Design System

- **Brand Typography Name**: `"dooms."` (Strictly lower-case with a trailing period).
- **Core Neo-Brutalist Palette**:
  - **Screaming Neon Lime Green** (`#CCFF00`): Primary focal token and intercept trigger.
  - **Deep Matte Charcoal Black** (`#111111`): Structural boundary and dark canvas.
  - **Minimalist White** (`#FFFFFF`): High-contrast typography and sharp borders.
  - **Accent Colors**: `#FF2A4B` (Doom Red), `#00F0FF` (Cyber Cyan), `#FFB800` (Electric Amber).
- **UI Layout Philosophy**: Sharp **1.5px structural borders**, zero soft drop shadows, zero rounded gradients, brutalist offset drop shadows, and **fluid CustomPainters running at 120Hz refresh targets**.

---

## 📱 Front-End App Screen Layout Matrix

```
┌────────────────────────────────────────────────────────────────────────┐
│                        dooms. VIEWPORT MATRIX                          │
├───────────────────┬───────────────────┬────────────────┬───────────────┤
│ SCREEN 1          │ SCREEN 2          │ SCREEN 3       │ SCREEN 4      │
│ Biometric Auth &  │ Central Control   │ Autonomy Hub   │ Identity &    │
│ Risk Profiling    │ Hub (Dial & Feed) │ (fof. & Gear)  │ Privacy Vault │
└───────────────────┴───────────────────┴────────────────┴───────────────┘
```

1. **Screen 1 - Biometric Auth & Behavioral Risk Profiling**:
   - Single-tap entry process (OTP + Biometric passkey ready).
   - 3-question sliding configuration panel mapping:
     - **Income Archetype**: Fixed salary, Freelance gig, Pocket money.
     - **Core Doom-Spending Vulnerability**: Quick-commerce (Zepto/Blinkit), Fashion drops (SNKRS/Zara), Dining/Dopamine delivery (Swiggy/Zomato).
     - **Alter-Ego Character Profile**: Hypebeast Spender, Ultimate Saver, Chaos King.
2. **Screen 2 - Central Control Hub (`DIAL`)**:
   - **Safe-to-Spend Daily Dial**: Segmented brutalist gauge showing remaining safe spend envelope.
   - **Massive Neon Lime Button**: `"⚡ I ALMOST DOOM-SPENT ⚡"` instant impulse interceptor.
   - **Real-time Ledger Feed**: High-contrast feed tracking intercepted spends, income inflows, and expenses.
   - **Global Natural Language Floating Action Track**: Conversational transaction logging at the bottom edge.
3. **Screen 3 - The CHIEF AI Financial Terminal (`CHIEF`)**:
   - Conversational AI CFO powered by Google Gemini multi-tier failover engine.
   - Generates CapEx/OpEx roadmaps, equipment bills of materials (BOM), and pushes deployed targets straight to the user's LOCK screen.
4. **Screen 4 - The Growth & Net Worth Hub (`GROW`)**:
   - Historical net worth growth curve tracking rescued capital and rescue velocity.
   - **B2B Infrastructure Ledger** displaying passive trail yield (0.5% - 1.0% ARR) and affiliate pipelines.
5. **Screen 5 - The Sovereignty Lock Screen (`LOCK`)**:
   - **The Fund of Freedom (`fof.`)**: 120Hz Dual-Wave Fluid Capsule CustomPainter rendering milestone progress (e.g., `"6.9 Months of Freedom Secured"`).
   - **The Side-Hustle Launchpad**: Technical line grid viewport tracking itemized Bill of Materials (BOM) with affiliate links.

---

## 🧠 Google Gemini 3-Tier Multi-Model AI Engine

- **Flagship Inference**: `gemini-3.7-flash` for multi-step financial planning and reasoning.
- **Failover Chain**: Automatic failover to `gemini-3.6-flash` and `gemini-3.5-flash` on HTTP 503/429 spikes.
- **Structured JSON Mode**: Strict JSON Schemas for transaction parsing:
  ```json
  {
    "amount": 340.0,
    "is_inflow": false,
    "was_doom_spend_intercepted": false,
    "category": "food",
    "label": "Starbucks via GPay"
  }
  ```
- **Automated Expense Roasts**: Gen Z behavioral roast engine delivering weekly spending diagnostics.
- **Offline Resilience**: Built-in heuristic fallback parsing engine ensuring 100% app functionality even when completely offline.

---

## 🗄️ Supabase Relational Database Engine & RLS

- `public.profiles`: User identity, income styles, financial personas, and survival burn rate.
- `public.sovereignty_vaults`: Fund of Freedom (`fof_vault`) and Side-Hustle Launchpad balances and targets.
- `public.launchpad_checklist`: Gear items, costs, checked status, and affiliate tracking parameters.
- `public.ledger_transactions`: Transaction logs with `was_doom_spend_intercepted` flags and B2B monetization tags.
- **Security**: Strict PostgreSQL Row Level Security (`auth.uid() = user_id`) on all tables.

---

## 💰 Native B2B Infrastructure Monetization

- **0.5% - 1.0% Passive Trail Engine**: Automated trail revenue tracking from partnered SEBI Liquid Mutual Funds & Decentro Smart Fixed Deposits.
- **Affiliate Bounty Tracking**: Injects affiliate referral parameters (`?utm_source=dooms_app&user_ref=...`) into Side-Hustle Gear Checklist items.
- **0% User Fee Guarantee**: Platform captures 100% of corporate revenue from B2B partner spreads without charging user subscription fees.

---

## 🚀 Getting Started

### 1. Prerequisites
- **Flutter SDK**: `>= 3.10.0` (Tested on Flutter 3.24.0 / Dart 3.5.0)
- **Android SDK**: API Level 21+ / Android 14 target

### 2. Quick Setup
```bash
# Clone the repository
git clone https://github.com/VardhanChinthirala/dooms_app.git
cd dooms_app

# Install dependencies
flutter pub get

# Run test suite
flutter test

# Run application locally
flutter run
```

### 3. Environment Variables (.env.example)

The repository includes a template file `.env.example`. To supply your own API keys:

1. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
2. Or pass them via Flutter's `--dart-define` runtime flags:
   ```bash
   flutter run \
     --dart-define=GEMINI_API_KEY=your_gemini_api_key \
     --dart-define=SUPABASE_URL=your_supabase_url \
     --dart-define=SUPABASE_ANON_KEY=your_anon_key
   ```

*(Note: If no keys are provided, dooms. automatically operates in offline mode with full local state persistence and synthetic AI parsing active!)*

---

## 🧪 Automated Test Suite

The project includes 21 comprehensive test suites covering unit, widget, and integration scenarios:

```bash
flutter test
```

| Test Area | Key Files Tested |
| :--- | :--- |
| **AI CFO & Multi-Tier Chain** | `test/gemini_ai_service_test.dart`, `test/ai_cfo_scenarios_and_persistence_test.dart` |
| **Transaction Parsing & Heuristics** | `test/gemini_parser_test.dart`, `test/upi_regex_matrix_test.dart` |
| **Auth State Machine & Routing** | `test/optimistic_auth_flow_test.dart`, `test/email_auth_and_greeting_test.dart` |
| **B2B Monetization & Trail Engine**| `test/monetization_3tier_engine_test.dart` |
| **Vault & Freedom Calculations** | `test/freedom_calculator_test.dart`, `test/startup_bom_architect_test.dart` |
| **UI & Industrial Design** | `test/industrial_design_and_mutation_test.dart`, `test/theme_toggle_test.dart` |

---

## 📄 License & Attribution

Built with Flutter, Google Gemini 3.7 Flash, and Supabase.
