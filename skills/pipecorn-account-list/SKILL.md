---
name: pipecorn-account-list
description: "Builds a target account (company) list from firmographic filters: industry, location, size or exact headcount, revenue, founding year, funding, headcount growth, website traffic, business model, NAF/NAICS codes or French SIRENs, companies employing given roles, and competitors of a company. Previews for free, imports after confirmation, and can save the result as a Pipecorn or Sales Navigator list. Use for ABM lists and company searches."
---

# Pipecorn Account List

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Preview before importing. `search_accounts` uses the daily and monthly company-import quota.
- Database by default. With `live: true` only industry, location, size, revenue and keyword work.
- Resolve location and industry IDs first. Never guess.

## Workflow

### 1. Filters

Map the request to `search_accounts` filters:
- Who: `included_industries` / `excluded_industries` plus a `keyword` for what the company sells, then `company_types`, `business_models`. `industry_codes` (`system: naf_rev2` or `naics`) only when the user gives codes or asks for them, or next to industries and keywords (see Building a list in the reference).
- Where: `included_locations` / `excluded_locations` (via `pipecorn:search_locations`).
- Size: `company_size` buckets, or `min_headcount` / `max_headcount` for an exact range; `min_revenue` / `max_revenue`.
- Momentum: `min_headcount_growth` (+ `headcount_growth_period`), `last_funding_within_days`, `min_last_funding_amount`, `min_monthly_visitors`, `min_monthly_visitor_growth`.
- Org: `with_job_titles` / `without_job_titles` (e.g. companies with a "Head of RevOps" but no "Sales Ops"), `departments` headcount.
- Lists: `included_company_lists` / `excluded_company_lists` (e.g. exclude current customers), `competitors_of`.
- France: `legal_ids` for SIRENs.

### 2. Preview

`pipecorn:preview_search_accounts` → count and samples, with the filters used in one line. Check the samples against the request; if several don't fit, change the filters, preview again and say what changed. Show how much import quota the run would use (`pipecorn:get_credits` shows what's left).

### 3. Import

On approval, `pipecorn:search_accounts` with the same filters and the agreed `limit`. Wait with `pipecorn:get_job_result`. Present: name, domain, industry, size, location, LinkedIn, plus the signal columns used as filters.

### 4. Save (optional)

Offer `pipecorn:create_list` with the companies (LinkedIn URL or domain + name). Default pushes to a new Sales Navigator list too; pass `live: false` if Sales Navigator isn't synced or the list is only for Pipecorn searches. Poll `pipecorn:get_list` until `FINISHED` and report `companies_not_found`.

### 5. Next step

Decision makers at these accounts → pipecorn-prospecting with `included_account_lists` set to the new list `id`, or pipecorn-abm.

## Gotchas

- An exclusion list of current customers avoids the most embarrassing outreach mistake. Ask if one exists.
- `company_size` buckets and `min_headcount` overlap; use one or the other.
- NAICS or NAF codes alone return companies registered under a code, which often isn't what they sell. Lead with industries and keywords.
- Funding and traffic filters are plan-gated; a 403 means the plan doesn't include them.
