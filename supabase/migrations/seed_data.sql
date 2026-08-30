-- ==============================================================================
-- dooms. Seed Data Fixtures - Realistic Indian Gen Z Doom-Spending & Intercepts
-- Migration: seed_data.sql
-- ==============================================================================

-- Mock User UUID: 00000000-0000-0000-0000-000000000001
do $$
declare
  mock_user_id uuid := '00000000-0000-0000-0000-000000000001';
begin
  -- 1. Insert Profile
  insert into public.profiles (id, full_name, income_style, financial_persona, doom_spend_vulnerability, survival_burn_rate)
  values (
    mock_user_id,
    'Aarav "Hype" Sharma',
    'freelance_gig',
    'hypebeast_spender',
    'quick_commerce',
    18500.00
  ) on conflict (id) do update set
    income_style = excluded.income_style,
    financial_persona = excluded.financial_persona,
    survival_burn_rate = excluded.survival_burn_rate;

  -- 2. Insert Sovereignty Vaults
  insert into public.sovereignty_vaults (user_id, vault_type, current_balance, target_amount, b2b_partner_allocation, partner_trail_rate)
  values 
    (mock_user_id, 'fof_vault', 62900.00, 111000.00, 40000.00, 0.0075),
    (mock_user_id, 'side_hustle_launchpad', 45000.00, 120000.00, 15000.00, 0.0050)
  on conflict (user_id, vault_type) do update set
    current_balance = excluded.current_balance,
    target_amount = excluded.target_amount,
    b2b_partner_allocation = excluded.b2b_partner_allocation;

  -- 3. Insert Launchpad Checklist
  delete from public.launchpad_checklist where user_id = mock_user_id;
  insert into public.launchpad_checklist (user_id, item_name, category, estimated_cost, is_checked, affiliate_link, bounty_payout_rate)
  values
    (mock_user_id, 'MacBook Air M3 (16GB/512GB)', 'hardware', 114900.00, false, 'https://amzn.to/dooms-macbook-m3?tag=dooms-21', 4.50),
    (mock_user_id, 'Claude Pro Tier Subscription (Annual)', 'saas', 19999.00, true, 'https://anthropic.com/?ref=dooms_pro', 10.00),
    (mock_user_id, 'Supabase Pro Compute Tier (Annual)', 'cloud', 24000.00, false, 'https://supabase.com/pricing?ref=dooms_dev', 8.00),
    (mock_user_id, 'Keychron V1 Mechanical Keyboard', 'hardware', 8499.00, true, 'https://keychron.in/?ref=dooms_v1', 5.00),
    (mock_user_id, 'Shure MV7X Podcasting Mic', 'hardware', 18999.00, false, 'https://amzn.to/dooms-shure-mic?tag=dooms-21', 5.00);

end $$;
