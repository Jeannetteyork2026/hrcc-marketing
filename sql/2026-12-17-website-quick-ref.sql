-- Website Quick Reference answers: let the public website read the short
-- Quick Reference answers again, and nothing else from the law cards.
--
-- Why: since the 2026-11-30 law-card lock (hr-compliance-compass
-- sql/2026-11-12-law-cards-by-plan-2-lock.sql) the website's public key reads
-- 0 rows from public.laws. That emptied the public state law pages
-- (/state-laws/<state> says "We are still reviewing ...") and made the free
-- 50-State Quick Reference download fall back to its 2026-10-06 backup copy.
--
-- Jeannette decided on 2026-12-17 that the 50-State Quick Reference stays free
-- for everyone. The full cards (requirements, exceptions, examples, talk
-- tracks) stay locked to each account's plan; this view does not expose them.
--
-- What it adds: public.website_quick_ref, a read-only view of published cards
-- for the 6 Quick Reference topics, with only the 8 columns the website uses.
-- It changes nothing in public.laws and no existing rule or view.
-- Safe to run more than once.
--
-- Undo:
--   drop view if exists public.website_quick_ref;

create or replace view public.website_quick_ref
with (security_invoker = false)
as
select l.state_code,
       l.category_key,
       l.law_status,
       l.quick_ref_display_value,
       l.min_wage_rate,
       l.formal_name,
       l.sources,
       l.last_reviewed
from public.laws l
where l.is_published = true
  and l.category_key in (
    'minimum_wage',
    'overtime_rules',
    'family_medical_leave',
    'paid_sick_leave',
    'pay_transparency',
    'final_pay_termination'
  );

-- Read-only for everyone. (A simple view like this one can pass writes
-- through to laws, so every right except SELECT is removed.)
revoke all on public.website_quick_ref from public, anon, authenticated;
grant select on public.website_quick_ref to anon, authenticated;

-- Check after running (website key, not signed in), expect about 300 rows:
--   select count(*) from public.website_quick_ref;
