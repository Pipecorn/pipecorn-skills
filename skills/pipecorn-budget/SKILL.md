---
name: pipecorn-budget
description: "Plans Pipecorn spend: reads the credit balance and plan quotas, prices a campaign before it runs (leads to extract, emails and mobiles to find, alerts to keep running), fits the plan into a budget, and recommends where credits go furthest. Use when the user asks what they can do with their credits, how much a campaign will cost, why credits went down, or how to stretch a budget."
---

# Pipecorn Budget

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- This skill plans; it never spends. Hand the approved plan to the skill that runs it.
- Credits (`credits.enrichment`) and plan quotas (`credits.daily_profile_scraping`, `credits.*_company_import`) are different budgets. Quotas reset on their own and can't be bought; credits can be topped up.
- Estimates use the reference's unit costs and the user's own find rates when known. Say they are maximums: only found data is charged.

## Workflow

### 1. Where things stand

`pipecorn:get_credits` → credit balance and each quota. `pipecorn:list_alerts` with `active: true` → recurring spend. Present both in plain words ("2,400 credits; 1,800 profiles left today; 3 alerts running").

### 2. Price the plan

Turn the goal into units. Example for "100 meetings this quarter":
- Reply and meeting rates (ask, or assume 5% replies, 2% meetings) → ~5,000 contacts.
- Extraction: 5,000 profiles → days of extraction quota at the plan's daily limit.
- Emails: 5,000 × 3 = 15,000 credits at most (minus CRM matches and leads that already have one).
- Mobiles: only for the top tier, e.g. 500 × 30 = 15,000 credits.
- Alerts: leads per run × runs per month × 1 credit (3 per company for hiring and stack alerts).

Use free previews (`pipecorn:preview_advanced_search_leads`, `pipecorn:preview_search_accounts`) to size each segment instead of guessing.

### 3. Fit the budget

If the plan exceeds the balance, propose, in this order:
1. Qualify before enriching (pipecorn-qualify, free): cut the 30–50% outside the ICP.
2. Reuse what exists: emails already on leads, CRM matches (free).
3. Emails for all, mobiles only for tier 1.
4. Narrow alerts that deliver leads nobody works; switch daily alerts to weekly.
5. Top up at https://app.pipecorn.com/settings/subscriptions/credits.

### 4. Deliver

A table: step, units, unit cost, max credits, quota used, when it runs. Total vs balance, and what's left for alerts. Then the first step to run and the skill that runs it.

## Gotchas

- "My credits dropped overnight" is usually an alert run. Check `pipecorn:get_alert` runs since yesterday.
- A `403 workspace_limit_exceeded` is a cap set by a workspace admin: buying credits won't lift it.
- A `422 Plan limit reached.` is a quota; it resets daily or monthly, credits don't help.
