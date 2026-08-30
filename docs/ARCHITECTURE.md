# 🏛️ dooms. System Architecture & Technical Specifications

> **dooms.** is an autonomous behavioral finance platform architected for Indian Gen Z, transforming impulse doom-spending into autonomous capital reserves (**The Fund of Freedom** & **The Side-Hustle Launchpad**).

---

## 1. High-Level System Architecture

The diagram below illustrates the end-to-end architecture: the Flutter Mobile Client, Supabase Edge Functions, the resilient 3-Tier Google Gemini Model Chain, local offline fallbacks, and the PostgreSQL database & vault write path for target deployments.

```mermaid
flowchart TD
    subgraph Client["📱 FLUTTER MOBILE CLIENT (Dart / 120Hz CustomPainters)"]
        UI["UI Viewport Matrix\n• Screen 1: Biometric Auth & Alter-Ego Profile\n• Screen 2: Safe-to-Spend Dial & Interceptor\n• Screen 3: Autonomy Hub (fof. & Gear Checklist)\n• Screen 4: Identity & Privacy Vault\n• Screen 5: Portfolio Net Worth & B2B Trails"]
        SM["DoomsAppState (State Machine)\n• Optimistic UI Updates\n• Biometrics & Voice Input\n• Notification Ingestion Engine (UPI)"]
        LocalCache["In-Memory Local Fallback Engine\n• Offline Transaction Cache\n• Heuristic Gen Z Roast & Parser"]
        UI --> SM
        SM <--> LocalCache
    end

    subgraph EdgeLayer["⚡ SERVERLESS BACKEND (Supabase Edge Functions / Deno)"]
        ChiefFn["CHIEF AI CFO Engine\n(/supabase/functions/chief)"]
        ChatFn["Gemini Chat Router\n(/supabase/functions/gemini-chat)"]
    end

    subgraph GeminiChain["🧠 GOOGLE GEMINI 3-TIER RESILIENT MODEL CHAIN"]
        T1["Tier 1: gemini-3.7-flash\n(Flagship Reasoning & Financial Structuring)"]
        T2["Tier 2: gemini-3.6-flash\n(Stable High-Throughput Fallback)"]
        T3["Tier 3: gemini-3.5-flash\n(Tertiary Resilient Failover)"]
        
        T1 -- "On 503 / 429 / Timeout" --> T2
        T2 -- "On 503 / 429 / Timeout" --> T3
    end

    subgraph Database["🗄️ SUPABASE POSTGRESQL & ROW LEVEL SECURITY (RLS)"]
        Profiles["public.profiles\n• Income Archetype\n• Alter-Ego Profile\n• Survival Burn Rate"]
        Vaults["public.sovereignty_vaults\n• Fund of Freedom (fof_vault)\n• Side-Hustle Launchpad"]
        Checklist["public.launchpad_checklist\n• Hardware/Software Gear\n• Affiliate Bounty Attribution"]
        Ledger["public.ledger_transactions\n• Intercepted Spends\n• Category Tagging & Inflows"]
        VaultWrite["LOCK Target Deployment Path\n(Direct Vault Allocation Triggers)"]
    end

    %% Client Connections
    SM -- "HTTPS / JWT Auth" --> ChiefFn
    SM -- "Direct SDK / REST (Offline-First)" --> Database
    SM -. "Fallback on complete outage" .-> LocalCache

    %% Edge to Gemini
    ChiefFn --> T1
    ChatFn --> T1

    %% Gemini to Client Response
    T1 -. "Structured JSON / Markdown" .-> ChiefFn
    T2 -. "Structured JSON / Markdown" .-> ChiefFn
    T3 -. "Structured JSON / Markdown" .-> ChiefFn
    ChiefFn --> SM

    %% Vault Write Path
    SM -- "Target Deployed on LOCK Screen" --> VaultWrite
    VaultWrite --> Vaults
    VaultWrite --> Checklist
    VaultWrite --> Ledger
```

---

## 2. CHIEF AI Chat Message Sequence & 3-Tier Failover

This sequence diagram depicts what happens when a user sends a query to the CHIEF AI CFO (e.g., `"I spend ₹8,000 on late-night Swiggy orders, how do I save for a MacBook?"`). It demonstrates automated multi-tier failover and the graceful local heuristic fallback.

```mermaid
sequenceDiagram
    autonumber
    actor User as 👤 User
    participant Flutter as 📱 Flutter Client (CHIEF UI)
    participant Edge as ⚡ Supabase Edge Function (/chief)
    participant Tier1 as 🧠 Tier 1 (gemini-3.7-flash)
    participant Tier2 as 🧠 Tier 2 (gemini-3.6-flash)
    participant Tier3 as 🧠 Tier 3 (gemini-3.5-flash)
    participant Offline as 🛡️ Local Heuristic Engine

    User->>Flutter: Types financial query or taps prompt
    Flutter->>Flutter: Renders optimistic user bubble
    Flutter->>Edge: POST /chief (prompt, user context, JWT)

    alt Edge Function Online & Gemini Tier 1 Available
        Edge->>Tier1: GenerateContentRequest (Financial Persona Prompt)
        Tier1-->>Edge: 200 OK (Structured JSON / Advice)
        Edge-->>Flutter: 200 OK (Clean Markdown + Actionable Milestones)
        Flutter->>User: Displays CHIEF response with zero lag
    else Tier 1 Busy (HTTP 503 / 429 / Timeout)
        Edge->>Tier1: GenerateContentRequest
        Tier1-->>Edge: 503 Service Unavailable / 429 Quota Exceeded
        Note over Edge,Tier2: Automated Failover to Tier 2
        Edge->>Tier2: GenerateContentRequest (Fallback)
        alt Tier 2 Succeeds
            Tier2-->>Edge: 200 OK (Synthesized Output)
            Edge-->>Flutter: 200 OK (Response Payload)
            Flutter->>User: Displays CHIEF response
        else Tier 2 Fails (503 / 429)
            Note over Edge,Tier3: Automated Failover to Tier 3
            Edge->>Tier3: GenerateContentRequest (Tertiary)
            alt Tier 3 Succeeds
                Tier3-->>Edge: 200 OK (Synthesized Output)
                Edge-->>Flutter: 200 OK (Response Payload)
                Flutter->>User: Displays CHIEF response
            else All 3 Tiers Unavailable / Network Disconnected
                Edge-->>Flutter: 500 / Network Error
                Flutter->>Offline: Invoke Local Gen Z Behavioral Heuristics
                Offline-->>Flutter: Return Offline Financial Roadmap
                Flutter->>User: Displays response with '⚠️ Offline Strategy Template' banner
            end
        end
    end
```

---

## 3. Repository Directory Structure

A clean, top-level layout engineered for rapid review and exploration:

```text
dooms_app/
├── .env.example                 # Environment variables template (safe to commit)
├── .gitignore                   # Comprehensive exclusion rules for credentials & binaries
├── README.md                    # Product vision, aesthetics, live screenshots & setup guide
├── pubspec.yaml                 # Flutter SDK & package dependencies
│
├── lib/                         # Core Flutter Application Code
│   ├── main.dart                # Application entry point & service bootstrap
│   ├── core/                    # Core Architecture Foundation
│   │   ├── constants/           # AppConstants & configuration enums
│   │   ├── painters/            # 120Hz CustomPainters (Aura, Fluid Capsule, Safe Dial)
│   │   ├── theme/               # Neo-Brutalist design tokens (AppColors, AppTypography)
│   │   └── widgets/             # Reusable brutalist buttons, cards, modals & sliders
│   ├── models/                  # Strong-typed Domain Entities
│   │   ├── user_profile.dart    # User persona & survival burn rate
│   │   ├── sovereignty_vault.dart # Fund of Freedom & Launchpad vaults
│   │   ├── launchpad_item.dart  # Side-hustle gear & affiliate tracking
│   │   ├── ledger_transaction.dart # Financial transactions & doom-spend flags
│   │   └── expense_roast.dart   # Gemini AI weekly roast model
│   ├── screens/                 # Front-End Viewport Screens
│   │   ├── main_viewport_scaffold.dart # 5-Tab Navigation Viewport
│   │   ├── auth/                # Screen 1: Biometric Auth & Archetype Profiler
│   │   ├── screen2_control_hub/ # Screen 2: Daily Safe Dial & Almost Doom-Spent Button
│   │   ├── screen3_autonomy_hub/# Screen 3: Fund of Freedom & Side-Hustle Gear
│   │   ├── screen4_identity_vault/# Screen 4: Weekly Spending Aura & Expense Roasts
│   │   ├── screen5_portfolio/   # Screen 5: Net Worth Graph & B2B Monetization Hub
│   │   └── splash/              # Marquee Brutalist Splash Screen
│   ├── services/                # Backend & Platform Integration Services
│   │   ├── gemini_ai_service.dart # Google Gemini 3-Tier AI Engine & JSON Parser
│   │   ├── supabase_service.dart  # Supabase BaaS Client & In-Memory Offline Cache
│   │   ├── notification_listener_service.dart # Real-Time Indian UPI Ingestion
│   │   ├── doom_alert_service.dart # Push Alerts & Intercept Triggers
│   │   ├── biometric_auth_service.dart # Fingerprint / Face ID Hardware Layer
│   │   ├── voice_input_service.dart # Speech-to-Text Conversational Input
│   │   └── monetization_service.dart # 3-Tier Multi-Stream Monetization Tracker
│   └── state/                   # Application State Management
│       └── dooms_app_state.dart # Global reactive state machine & optimistic routing
│
├── supabase/                    # Backend as a Service (BaaS) Infrastructure
│   ├── schema.sql               # Consolidated database schema & RLS policies
│   ├── functions/               # Deno Serverless Edge Functions
│   │   ├── chief/               # Multi-tier Gemini CFO inference endpoint
│   │   └── gemini-chat/         # Lightweight transaction parsing proxy
│   └── migrations/              # Incremental SQL migration scripts & seed fixtures
│       ├── 20260818_init_ledger_schema.sql
│       ├── 20260819000000_initial_schema.sql
│       └── seed_data.sql
│
├── test/                        # Comprehensive Automated Test Suite (21 Test Files)
│   ├── ai_cfo_scenarios_and_persistence_test.dart
│   ├── alter_ego_avatar_profile_test.dart
│   ├── api_diagnosis_test.dart
│   ├── app_lifecycle_routing_test.dart
│   ├── daily_envelope_and_cold_start_test.dart
│   ├── email_auth_and_greeting_test.dart
│   ├── freedom_calculator_test.dart
│   ├── gemini_ai_service_test.dart
│   ├── gemini_live_e2e_test.dart
│   ├── gemini_parser_test.dart
│   ├── industrial_design_and_mutation_test.dart
│   ├── monetization_3tier_engine_test.dart
│   ├── notification_listener_test.dart
│   ├── optimistic_auth_flow_test.dart
│   ├── portfolio_hub_screen_test.dart
│   ├── startup_bom_architect_test.dart
│   ├── supabase_service_test.dart
│   ├── theme_toggle_test.dart
│   ├── upi_regex_matrix_test.dart
│   ├── voice_and_alert_engine_test.dart
│   └── widget_test.dart
│
├── docs/                        # Architecture & Release Documentation
│   ├── ARCHITECTURE.md          # Technical specifications, Mermaid diagrams & sequence flows
│   ├── RELEASES.md              # APK download guide & build instructions
│   └── screenshots/             # High-resolution production app screenshots
│
└── bin/                         # Developer CLI Utilities
    └── test_gemini_live.dart    # Standalone terminal test harness for Gemini API
```
