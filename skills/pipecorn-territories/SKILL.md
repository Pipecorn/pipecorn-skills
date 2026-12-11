---
name: pipecorn-territories
description: "Designs sales territories with free Pipecorn counts: splits a market into balanced territories by geography, industry or company size, counts the accounts and buyers in each, and assigns them to reps by capacity. Optionally builds each rep's account list after confirmation. Use when the user plans territories, splits accounts between reps, sets up a new region or rebalances a team."
---

# Pipecorn Territories

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Sizing uses previews only: free, no quota. Building the lists uses the company-import quota and is confirmed per territory.
- Territories must not overlap. Every split uses mutually exclusive filters (e.g. excluded locations on the catch-all).
- Counts are estimates. Say so, and keep a 10% tolerance when balancing.

## Workflow

### 1. Inputs

Market definition (or a persona / pipecorn-icp output), the reps (names, seniority, languages, home base), capacity per rep (accounts they can work), and the split logic the user prefers: geography, vertical, company size (SMB / mid-market / enterprise), or a mix.

### 2. Count the cells

Resolve IDs once (`pipecorn:search_locations`, `pipecorn:search_industries`). For each candidate cell (e.g. region × size band), run `pipecorn:preview_search_accounts` → account count, and `pipecorn:preview_advanced_search_leads` with the buyer titles → buyer count.

### 3. Balance

Group cells into one territory per rep so that each has a similar number of accounts weighted by value (enterprise accounts count more than SMB; agree on weights), and respects language and travel. Show the alternatives when two splits are close.

| Territory | Rep | Cells | Accounts | Buyers | Weighted load |
|---|---|---|---|---|---|

Flag over- and under-loaded territories, and white space no one covers.

### 4. Build the lists (optional)

Per territory, on approval: `pipecorn:search_accounts` with the territory's filters and a `limit`, `pipecorn:get_job_result`, then `pipecorn:create_list` named "[Territory] – [Rep]" (`live: true` pushes it to Sales Navigator for the rep; `live: false` keeps it in Pipecorn). Check the total against the company-import quota (`pipecorn:get_credits`) and spread over days if needed.

### 5. Hand-off

Each rep can now run pipecorn-prospecting or pipecorn-abm with `included_account_lists` set to their list, and an alert per territory (pipecorn-growth-signals).

## Gotchas

- A capital region (Île-de-France, Greater London) often holds half the accounts. Split it by size or vertical.
- Headquarters location decides the territory by default; multi-site companies may need a named-account exception list.
- Recount every quarter: markets move and new companies appear.
