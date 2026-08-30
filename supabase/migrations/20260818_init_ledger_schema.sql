-- ==============================================================================
-- dooms. Database Schema - Autonomous Behavioral Finance Engine for Indian Gen Z
-- Migration: 20260818_init_ledger_schema.sql
-- ==============================================================================

-- 1. Enable UUID Extension
create extension if not exists "uuid-ossp";

-- 2. Profiles Table: User Identity, Income Archetype, Vulnerabilities & Burn Rate
create table if not exists public.profiles (
  id uuid references auth.users on delete cascade primary key,
  full_name text,
  income_style text check (income_style in ('fixed_salary', 'freelance_gig', 'pocket_money')),
  financial_persona text check (financial_persona in ('hypebeast_spender', 'ultimate_saver', 'chaos_king')),
  doom_spend_vulnerability text check (doom_spend_vulnerability in ('quick_commerce', 'fashion_drops', 'dining_delivery')),
  survival_burn_rate numeric(12, 2) default 15000.00 not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 3. Sovereignty Vaults Table: Core Fund of Freedom & Side-Hustle Launchpad Stores
create table if not exists public.sovereignty_vaults (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  vault_type text check (vault_type in ('fof_vault', 'side_hustle_launchpad')) not null,
  current_balance numeric(12, 2) default 0.00 not null,
  target_amount numeric(12, 2) default 0.00 not null,
  b2b_partner_allocation numeric(12, 2) default 0.00 not null,
  partner_trail_rate numeric(5, 4) default 0.0075 not null, -- 0.75% default trail fee
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null,
  unique(user_id, vault_type)
);

-- 4. Launchpad Gear & Tool Checklist Table: Hardware/SaaS Targets with Affiliate Identifiers
create table if not exists public.launchpad_checklist (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  item_name text not null,
  category text default 'hardware',
  estimated_cost numeric(12, 2) not null,
  is_checked boolean default false not null,
  affiliate_link text,
  bounty_payout_rate numeric(5, 2) default 5.00, -- e.g. 5% affiliate bounty
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 5. Ledger Transactions Table: High-Frequency Transactional Accounting with Intercept Flags
create table if not exists public.ledger_transactions (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  amount numeric(12, 2) not null,
  is_inflow boolean default false not null,
  was_doom_spend_intercepted boolean default false not null,
  category text not null,
  label text,
  monetization_source text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 6. Row Level Security (RLS) Configuration
alter table public.profiles enable row level security;
alter table public.sovereignty_vaults enable row level security;
alter table public.launchpad_checklist enable row level security;
alter table public.ledger_transactions enable row level security;

-- 7. Strict RLS Policies (Auth User Isolation)
drop policy if exists "Profiles RLS" on public.profiles;
create policy "Profiles RLS" on public.profiles for all using (auth.uid() = id);

drop policy if exists "Vaults RLS" on public.sovereignty_vaults;
create policy "Vaults RLS" on public.sovereignty_vaults for all using (auth.uid() = user_id);

drop policy if exists "Checklist RLS" on public.launchpad_checklist;
create policy "Checklist RLS" on public.launchpad_checklist for all using (auth.uid() = user_id);

drop policy if exists "Ledger RLS" on public.ledger_transactions;
create policy "Ledger RLS" on public.ledger_transactions for all using (auth.uid() = user_id);

-- 8. Performance Indexes
create index if not exists idx_ledger_transactions_user_date on public.ledger_transactions (user_id, created_at desc);
create index if not exists idx_ledger_transactions_intercepted on public.ledger_transactions (user_id, was_doom_spend_intercepted);
create index if not exists idx_sovereignty_vaults_user on public.sovereignty_vaults (user_id);
create index if not exists idx_launchpad_checklist_user on public.launchpad_checklist (user_id);

-- 9. Automated Trigger Function: Intercepted Doom Spend to Sovereignty Vault Routing
create or replace function public.handle_intercepted_doom_spend()
returns trigger as $$
begin
  if new.was_doom_spend_intercepted = true then
    -- Automatically credit the Fund of Freedom (fof_vault)
    update public.sovereignty_vaults
    set current_balance = current_balance + new.amount,
        updated_at = timezone('utc'::text, now())
    where user_id = new.user_id and vault_type = 'fof_vault';
  end if;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_doom_spend_intercepted on public.ledger_transactions;
create trigger on_doom_spend_intercepted
  after insert on public.ledger_transactions
  for each row execute function public.handle_intercepted_doom_spend();

-- 10. Automated User Initialization Trigger (Creates default vaults & onboarding checklist on signup)
create or replace function public.handle_new_user_setup()
returns trigger as $$
begin
  -- 1. Create Default Profile
  insert into public.profiles (id, full_name, income_style, financial_persona, survival_burn_rate)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', 'Anonymous Rebel'),
    'fixed_salary',
    'hypebeast_spender',
    18000.00
  );

  -- 2. Create Fund of Freedom Vault (6-month default survival target: ₹1,08,000)
  insert into public.sovereignty_vaults (user_id, vault_type, current_balance, target_amount, b2b_partner_allocation, partner_trail_rate)
  values (new.id, 'fof_vault', 34500.00, 108000.00, 25000.00, 0.0075);

  -- 3. Create Side-Hustle Launchpad Vault (Initial goal: ₹1,20,000)
  insert into public.sovereignty_vaults (user_id, vault_type, current_balance, target_amount, b2b_partner_allocation, partner_trail_rate)
  values (new.id, 'side_hustle_launchpad', 45000.00, 120000.00, 0.00, 0.0050);

  -- 4. Pre-populate Launchpad Gear & Tool Checklist with affiliate tracking markers
  insert into public.launchpad_checklist (user_id, item_name, category, estimated_cost, is_checked, affiliate_link, bounty_payout_rate)
  values 
    (new.id, 'MacBook Air M3 (16GB/512GB)', 'hardware', 114900.00, false, 'https://amzn.to/dooms-macbook-m3?tag=dooms-21', 4.50),
    (new.id, 'Claude Pro Tier Subscription (Annual)', 'saas', 19999.00, true, 'https://anthropic.com/?ref=dooms_pro', 10.00),
    (new.id, 'Supabase Pro Compute Tier (Annual)', 'cloud', 24000.00, false, 'https://supabase.com/pricing?ref=dooms_dev', 8.00),
    (new.id, 'Keychron V1 Mechanical Keyboard', 'hardware', 8499.00, true, 'https://keychron.in/?ref=dooms_v1', 5.00),
    (new.id, 'Dell 27" 4K USB-C Hub Monitor', 'hardware', 32000.00, false, 'https://dell.to/dooms-4k?tag=dooms-21', 3.50);

  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user_setup();
