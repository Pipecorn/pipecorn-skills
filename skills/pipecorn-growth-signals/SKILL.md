---
name: pipecorn-growth-signals
description: "Finds companies with momentum: recent funding rounds, fast headcount growth overall or in one department, rising website traffic. Imports them as a target list and can set an alert for companies that newly match. Use when the user asks for recently funded companies, fast-growing startups, scale-ups, or teams that are growing."
---

# Pipecorn Growth Signals

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Two engines: the Pipecorn database (`search_accounts` with funding, growth and traffic filters; default) and live Sales Navigator (`find_growing_companies`, department-level growth, needs a synced Sales Navigator). Use the database unless the user needs department headcount on live data.
- Preview before importing; imports use the company-import quota.
- Signal filters are plan-gated. A 403 means the plan doesn't include them: say so.

## Workflow

### 1. Pick the signal

- Funding: `last_funding_within_days`, `min_last_funding_amount` / `max_last_funding_amount`.
- Growth: `min_headcount_growth` with `headcount_growth_period` (`mom`, `qoq`, `six_months`, `yoy`), or `departments` for a department's headcount.
- Traffic: `min_monthly_visitors`, `min_monthly_visitor_growth` with `monthly_visitor_growth_period`.

Combine with firmographics (industry, location, size) so the list stays targeted. Resolve IDs with `pipecorn:search_locations` and `pipecorn:search_industries`.

### 2. Database route

`pipecorn:preview_search_accounts` → count and samples, then on approval `pipecorn:search_accounts` with the agreed `limit`. Wait with `pipecorn:get_job_result`.

### 3. Live department route (Sales Navigator)

`pipecorn:get_account_status` first. Then `pipecorn:find_growing_companies` with ONE approach: company-wide (`min_headcount_growth_percentage` / `max_…`, no `department`) or department (`department` + department headcount or growth bounds). Locations come from `source: 'live'`. Poll `pipecorn:get_list`.

### 4. Deliver

Table with the signal columns (funding date and amount, growth %, traffic). Explain why each signal matters for the user's offer: fresh funding → new budget and hiring; a growing team → new tooling needs; traffic growth → demand scaling.

### 5. Keep it running

`pipecorn:create_company_signal_alert` with the same database filters. Ask in a separate turn whether they want what already matches today or only what's new (`skip_first_run`). Each company a run adds costs 1 credit.

## Gotchas

- Funding announcements lag; companies are swarmed by vendors in the first 2 weeks. Days 15–90 after a round often land better.
- Headcount growth on a 10-person company is noisy (one hire = +10%). Set a minimum size.
- Mixing the company-wide and department approaches in `find_growing_companies` is rejected.
