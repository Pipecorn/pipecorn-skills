---
name: pipecorn-tam
description: "Sizes a market for free with Pipecorn previews: counts matching companies and decision makers by segment (country, industry, company size, tech stack), and turns them into a TAM/SAM table with sample accounts. Spends no credits and no quota. Use when the user asks how many companies or people match, how big a market is, or wants to compare segments before running anything."
---

# Pipecorn TAM Sizing

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Previews only. This skill never calls an extracting or enrichment tool. If the user wants the list, hand off to pipecorn-account-list or pipecorn-prospecting.
- Counts are estimates (tech-stack counts are exact). Say so.
- Every segment uses the same filter logic, so the numbers compare.

## Workflow

### 1. Define the segments

Ask for, or infer: geography, industries, company size bands, optional stack (technologies used or not), and the buyer titles. Propose a segment grid, for example 3 countries × 3 size bands.

Resolve IDs once: `pipecorn:search_locations`, `pipecorn:search_industries`, `pipecorn:search_technologies`.

### 2. Count companies

For each segment, `pipecorn:preview_search_accounts` with the filters → `total_count` and samples. With a stack filter, use `pipecorn:preview_search_accounts_by_stack` instead.

### 3. Count people

For each segment, `pipecorn:preview_advanced_search_leads` with the same company filters plus `job_titles` (or `persona_id`) and `seniority_levels` → buyer count.

### 4. Present

| Segment | Companies | Buyers | Buyers / company | Sample accounts |
|---|---|---|---|---|

Then:
- **TAM**: all segments. **SAM**: the segments the user can serve today (language, region, size).
- The densest segment (buyers per company) and the largest one.
- What extracting it would use: companies → company-import quota, people → profile-extraction quota, emails → about 3 credits per email found. Call `pipecorn:get_credits` to compare with what's left.

### 5. Next step

Offer to build the top segment as a list (pipecorn-account-list or pipecorn-prospecting), or to save the buyer definition as a persona (pipecorn-icp).

## Gotchas

- Preview runs on the database. Don't mix in live-only filters.
- Many small segments add up to many calls: group them when the user only needs an order of magnitude.
- A count of 0 usually means a location or industry ID from the wrong source, not an empty market. Recheck the IDs.
