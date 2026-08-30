-- ============================================================================
-- DOOMS. BEHAVIORAL FINANCE ENGINE: PRODUCTION POSTGRESQL DDL
-- Localized Storage Pipeline: AWS Mumbai (ap-south-1)
-- ============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- 2. SCHEMA TABLES
-- ============================================================================

-- Table 1: User Profiles Table
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    full_name TEXT NOT NULL DEFAULT 'Anonymous Rebel',
    income_style TEXT NOT NULL CHECK (income_style IN ('fixed_salary', 'freelance_gig', 'pocket_money')) DEFAULT 'fixed_salary',
    financial_persona TEXT NOT NULL CHECK (financial_persona IN ('hypebeast_spender', 'ultimate_saver', 'chaos_king')) DEFAULT 'hypebeast_spender',
    doom_spend_vulnerability TEXT NOT NULL CHECK (doom_spend_vulnerability IN ('quick_commerce', 'fashion_drops', 'dining_delivery')) DEFAULT 'quick_commerce',
    monthly_income NUMERIC(12, 2) NOT NULL DEFAULT 50000.00 CHECK (monthly_income >= 0),
    monthly_savings_target NUMERIC(12, 2) NOT NULL DEFAULT 15000.00 CHECK (monthly_savings_target >= 0),
    survival_burn_rate NUMERIC(12, 2) NOT NULL DEFAULT 15000.00 CHECK (survival_burn_rate >= 0),
    daily_spending_envelope NUMERIC(12, 2) CHECK (daily_spending_envelope >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table 2: Sovereignty Vaults Table (Fund of Freedom & Side-Hustle Launchpad)
CREATE TABLE IF NOT EXISTS public.sovereignty_vaults (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    vault_type TEXT NOT NULL CHECK (vault_type IN ('fof_vault', 'side_hustle_launchpad')),
    current_balance NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (current_balance >= 0),
    target_amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (target_amount >= 0),
    b2b_partner_allocation NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (b2b_partner_allocation >= 0),
    partner_trail_rate NUMERIC(6, 4) NOT NULL DEFAULT 0.0075 CHECK (partner_trail_rate >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_user_vault UNIQUE (user_id, vault_type)
);

-- Table 3: Side-Hustle Launchpad Checklist Table
CREATE TABLE IF NOT EXISTS public.launchpad_checklist (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    item_name TEXT NOT NULL,
    category TEXT NOT NULL DEFAULT 'hardware',
    estimated_cost NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (estimated_cost >= 0),
    is_checked BOOLEAN NOT NULL DEFAULT FALSE,
    affiliate_link TEXT,
    bounty_payout_rate NUMERIC(5, 2) NOT NULL DEFAULT 5.00 CHECK (bounty_payout_rate >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table 4: Ledger Transactions Table (Immutable Financial Records)
CREATE TABLE IF NOT EXISTS public.ledger_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    is_inflow BOOLEAN NOT NULL DEFAULT FALSE,
    was_doom_spend_intercepted BOOLEAN NOT NULL DEFAULT FALSE,
    category TEXT NOT NULL CHECK (category IN (
        'food', 
        'travel', 
        'rent', 
        'utilities', 
        'entertainment', 
        'quick_commerce', 
        'side_gig', 
        'clothing'
    )),
    label TEXT,
    monetization_source TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table 5: Launchpad Chat Sessions Table
CREATE TABLE IF NOT EXISTS public.launchpad_chat_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    target_index INT NOT NULL DEFAULT 1,
    title TEXT,
    is_locked BOOLEAN NOT NULL DEFAULT FALSE,
    finalized_target JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Table 6: Launchpad Chat Messages Table
CREATE TABLE IF NOT EXISTS public.launchpad_chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID NOT NULL REFERENCES public.launchpad_chat_sessions(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    text TEXT NOT NULL,
    is_user BOOLEAN NOT NULL,
    is_locked BOOLEAN NOT NULL DEFAULT FALSE,
    finalized_target JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- 3. HIGH-PERFORMANCE B-TREE INDEXES
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_profiles_persona ON public.profiles(financial_persona);
CREATE INDEX IF NOT EXISTS idx_vaults_user_id ON public.sovereignty_vaults(user_id);
CREATE INDEX IF NOT EXISTS idx_checklist_user_id ON public.launchpad_checklist(user_id);
CREATE INDEX IF NOT EXISTS idx_checklist_checked ON public.launchpad_checklist(user_id, is_checked);
CREATE INDEX IF NOT EXISTS idx_ledger_user_id ON public.ledger_transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_ledger_user_created ON public.ledger_transactions(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ledger_intercepted ON public.ledger_transactions(user_id, was_doom_spend_intercepted);
CREATE INDEX IF NOT EXISTS idx_ledger_category ON public.ledger_transactions(user_id, category);
CREATE INDEX IF NOT EXISTS idx_chat_sessions_user ON public.launchpad_chat_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_session ON public.launchpad_chat_messages(session_id);

-- ============================================================================
-- 4. ROW-LEVEL SECURITY (RLS) MANDATE
-- ============================================================================

-- Enable RLS across all 4 production tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sovereignty_vaults ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.launchpad_checklist ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ledger_transactions ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
CREATE POLICY "profiles_select_own" ON public.profiles
    FOR SELECT USING (auth.uid() = id);

DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
CREATE POLICY "profiles_insert_own" ON public.profiles
    FOR INSERT WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
CREATE POLICY "profiles_update_own" ON public.profiles
    FOR UPDATE USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "profiles_delete_own" ON public.profiles;
CREATE POLICY "profiles_delete_own" ON public.profiles
    FOR DELETE USING (auth.uid() = id);

-- Sovereignty Vaults Policies
DROP POLICY IF EXISTS "vaults_all_own" ON public.sovereignty_vaults;
CREATE POLICY "vaults_all_own" ON public.sovereignty_vaults
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Launchpad Checklist Policies
DROP POLICY IF EXISTS "checklist_all_own" ON public.launchpad_checklist;
CREATE POLICY "checklist_all_own" ON public.launchpad_checklist
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Ledger Transactions Policies
DROP POLICY IF EXISTS "ledger_all_own" ON public.ledger_transactions;
CREATE POLICY "ledger_all_own" ON public.ledger_transactions
    FOR ALL USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- ============================================================================
-- 5. AUTOMATED RELATIONAL DATABASE TRIGGER ENGINE
-- ============================================================================

-- Function: Intercepted Doom Spend & Side-Gig Inflow Balancer
CREATE OR REPLACE FUNCTION public.handle_intercepted_doom_spend()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
    -- Trigger Constraint A: When was_doom_spend_intercepted is TRUE,
    -- increment current_balance in sovereignty_vaults for fof_vault.
    IF NEW.was_doom_spend_intercepted = TRUE THEN
        UPDATE public.sovereignty_vaults
        SET 
            current_balance = current_balance + NEW.amount,
            updated_at = NOW()
        WHERE user_id = NEW.user_id 
          AND vault_type = 'fof_vault';
    END IF;

    -- Trigger Constraint B: When is_inflow is TRUE and category is 'side_gig',
    -- increment current_balance in sovereignty_vaults for side_hustle_launchpad.
    IF NEW.is_inflow = TRUE AND NEW.category = 'side_gig' THEN
        UPDATE public.sovereignty_vaults
        SET 
            current_balance = current_balance + NEW.amount,
            updated_at = NOW()
        WHERE user_id = NEW.user_id 
          AND vault_type = 'side_hustle_launchpad';
    END IF;

    RETURN NEW;
END;
$$;

-- Trigger: Execute after each row insertion into ledger_transactions
DROP TRIGGER IF EXISTS trg_on_ledger_transaction_inserted ON public.ledger_transactions;
CREATE TRIGGER trg_on_ledger_transaction_inserted
    AFTER INSERT ON public.ledger_transactions
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_intercepted_doom_spend();

-- ============================================================================
-- 6. AUTOMATED USER ONBOARDING PROVISIONING TRIGGER
-- ============================================================================

CREATE OR REPLACE FUNCTION public.handle_new_user_provisioning()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
    -- 1. Create Default Profile Record
    INSERT INTO public.profiles (
        id, 
        full_name, 
        income_style, 
        financial_persona, 
        doom_spend_vulnerability, 
        monthly_income,
        monthly_savings_target,
        survival_burn_rate
    )
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'full_name', 'Anonymous Rebel'),
        'fixed_salary',
        'hypebeast_spender',
        'quick_commerce',
        COALESCE((NEW.raw_user_meta_data->>'monthly_income')::numeric, 50000.00),
        COALESCE((NEW.raw_user_meta_data->>'monthly_savings_target')::numeric, 15000.00),
        15000.00
    )
    ON CONFLICT (id) DO NOTHING;

    -- 2. Create Fund of Freedom Vault
    INSERT INTO public.sovereignty_vaults (
        user_id,
        vault_type,
        current_balance,
        target_amount,
        b2b_partner_allocation,
        partner_trail_rate
    )
    VALUES (
        NEW.id,
        'fof_vault',
        0.00,
        90000.00,
        0.00,
        0.0075
    )
    ON CONFLICT (user_id, vault_type) DO NOTHING;

    -- 3. Create Side-Hustle Launchpad Vault
    INSERT INTO public.sovereignty_vaults (
        user_id,
        vault_type,
        current_balance,
        target_amount,
        b2b_partner_allocation,
        partner_trail_rate
    )
    VALUES (
        NEW.id,
        'side_hustle_launchpad',
        0.00,
        120000.00,
        0.00,
        0.0050
    )
    ON CONFLICT (user_id, vault_type) DO NOTHING;

    RETURN NEW;
END;
$$;

-- Trigger on auth.users for new user signups
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user_provisioning();
