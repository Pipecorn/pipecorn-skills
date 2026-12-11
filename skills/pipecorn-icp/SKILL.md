---
name: pipecorn-icp
description: "Defines the user's ideal customer profile and buyer personas from their best customers and offer, validates them with free Pipecorn previews, and saves them as Pipecorn personas that every lead search, warm intro and alert can reuse. Use when the user wants to define, refine or save an ICP or persona, or asks who they should target."
---

# Pipecorn ICP & Personas

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- An ICP describes companies; a persona describes the people to contact there. Keep them separate.
- Validate every definition with free previews before saving it.
- Before `create_persona` or `update_persona`, ask in a separate turn: "Do you want AI to expand the job titles?" (`ai_expand_job_titles`).
- `delete_persona` is permanent. Confirm by name.

## Workflow

### 1. Learn from the best customers

Ask for 3–10 best customers (domains or LinkedIn URLs) and, if available, the people who bought. Enrich with `pipecorn:enrich_account` (1 credit each, confirm the total) and optionally `pipecorn:enrich_lead` for the buyers. Look for the shared pattern: industry, size band, geography, business model, growth, stack, buyer title and seniority.

### 2. Draft

```
ICP: [industries] · [size] · [geography] · [business model] · [trigger: funding / hiring / growth / stack]
Exclusions: [current customers, competitors, segments that churn]
Personas:
  - Economic buyer: titles, seniority, what they care about
  - Champion: titles, seniority, daily pain
  - User: titles
```

### 3. Validate with free previews

- Companies: `pipecorn:preview_search_accounts` → count and samples. Too many → tighten; too few → loosen.
- People per persona: `pipecorn:preview_advanced_search_leads` with the titles, locations and industries → count and samples. Remove titles whose samples are off.

Show the counts so the user sees the market each definition opens (pipecorn-tam for a full grid).

### 4. Save

Check existing personas with `pipecorn:list_personas` to avoid duplicates. Ask about `ai_expand_job_titles`. Then `pipecorn:create_persona` (`name`, `job_titles`, `excluded_job_titles`, `included_industries`, `included_locations`, `company_size`, `description`), or `pipecorn:update_persona` with the `uuid` for an existing one.

### 5. Use it

The persona's `persona_id` now drives `advanced_search_leads`, `find_warm_intros` and `find_account_warm_intros`. Offer a first search (pipecorn-prospecting).

## Gotchas

- Titles are the biggest lever: "Head of Growth" in a startup and in an enterprise are different jobs. Pair titles with company size.
- Industry and location fields take IDs from `pipecorn:search_industries` and `pipecorn:search_locations`.
- An ICP built from 2 customers is a guess. Say how confident the pattern is.
