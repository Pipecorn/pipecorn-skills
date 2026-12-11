---
name: pipecorn-new-hires
description: "Finds people who just started a role matching the user's buyer (e.g. new VP Sales, new Head of Marketing) in their first 90 days, through a recurring Pipecorn alert on the people database, and turns them into timely outreach. Use when the user wants newly hired or newly promoted decision makers. For tracking job moves of contacts they already know, use pipecorn-champion-tracking."
---

# Pipecorn New Hires

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- `find_new_hires` creates a recurring alert. Creating it is free; each run costs 1 credit per lead it delivers. It uses an alert slot.
- Database by default (no LinkedIn needed; a new hire started in the last 90 days, and each run skips people already delivered). `live: true` only on request, as a Sales Navigator saved search; the database-only filters then answer 422.
- Confirm the filters and a realistic run size before creating it.

## Workflow

### 1. Define the role

`included_job_titles` (with variants), `excluded_job_titles`, `seniority_levels`, `functions`, and `hire_type`: `new_hire` (joined a new company), `promoted` (new role, same company), or omit for both. Narrow with `company_size`, `included_industries`, `included_locations` (via `pipecorn:search_locations`), `keyword`, `years_at_current_company`, `years_in_current_position`.

### 2. Size it

Run `pipecorn:preview_advanced_search_leads` with the same titles, locations, industries and size as a rough proxy for the population; the alert only delivers the recent joiners among them. Recommend tightening filters if the expected weekly volume exceeds what the user can work.

### 3. Create

Confirm: filters, frequency (`daily` default, `weekly`, `monthly`), "1 credit per lead delivered", whether they want a `webhook_url`, and in a separate turn whether to deliver what already matches today or only new ones from now (`skip_first_run`). Then `pipecorn:find_new_hires` with a clear `name`. Keep the alert id.

### 4. Work the runs

`pipecorn:get_alert` (with `since`) → each run's lead search → `pipecorn:get_search`. For each new hire: company fit (`pipecorn:enrich_account` if needed), then a message in the first 90 days: welcome, a relevant insight, and an offer tied to their likely first-quarter goals (pipecorn-outreach).

## Gotchas

- New leaders review their stack in the first 90 days; after that the window closes.
- Promotions are a softer signal than new hires: same stack, bigger scope.
- Too broad an alert drains credits daily. Start weekly with tight titles.
