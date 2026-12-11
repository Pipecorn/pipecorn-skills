---
name: pipecorn-abm
description: "Runs an account-based campaign on a set of target accounts end to end: picks or builds the account list, maps the buying committee at each, finds warm paths, enriches only the people who matter, and prepares per-account messaging and a push to the CRM or sequencer. Use when the user wants an ABM play, a tier-1 account plan, or to 'go after' a list of named companies."
---

# Pipecorn ABM

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- This skill orchestrates other skills. Follow each one's rules, previews and confirmations.
- Agree on a total budget before starting (quota for extraction, credits for enrichment and research) and report spend against it at each step.
- Depth over breadth: 10 accounts done well beat 200 done badly. Suggest tiers.
- Explicit opt-out, suppression and do-not-contact signals exclude a person from every step.

## Workflow

### 1. Accounts

From the user's list (names, domains, LinkedIn URLs), a saved list (`pipecorn:get_lists` → `pipecorn:get_list`), or build one (pipecorn-account-list, pipecorn-lookalike, pipecorn-tech-stack, pipecorn-growth-signals). Resolve each with `pipecorn:enrich_account` (1 credit each) for its `company_linkedin_id`.

Tier them: **Tier 1** (≤ 10, full research), **Tier 2** (committee + light research), **Tier 3** (committee only).

### 2. Research (Tier 1)

Per account, pipecorn-account-research: headcount trend (free), posts (free), optionally stack and jobs (paid, confirm). One-line "why now" per account.

### 3. Buying committee

Agree on personas (pipecorn-icp or a `persona_id`). Then, per account, `pipecorn:search_leads_in_company` with the persona's titles and a small `limit` (3–8). Or, for many accounts at once, save them as a list (`pipecorn:create_list`, `live: false`) and run one `pipecorn:advanced_search_leads` with `included_account_lists` after a preview.

### 4. Warm paths (Sales Navigator)

For Tier 1, `pipecorn:find_account_warm_intros` per account (free, `limit` ≤ 10). Note the strongest path per account.

### 5. Qualify and enrich

pipecorn-qualify on the extracted leads (free). Then confirm and enrich emails for the qualified ones (`pipecorn:bulk_enrich_contacts`, 3 credits per email found); phones only for Tier 1 on request.

### 6. Plan

One table: account, tier, why now, committee (name, role, email ✓/✗), warm path, first touch (intro ask or cold), owner. Then hand off: messaging per persona (pipecorn-outreach), cadence (pipecorn-sequence), push (pipecorn-crm). Suggest pipecorn-champion-tracking on the committee to catch moves.

## Gotchas

- Many accounts × committee extraction can exhaust the daily extraction quota. Check `pipecorn:get_credits` and spread across days if needed.
- Contact 2–3 people per account in a coordinated way, not the whole committee on day one.
- Reuse emails already in the search results before paying to enrich.
