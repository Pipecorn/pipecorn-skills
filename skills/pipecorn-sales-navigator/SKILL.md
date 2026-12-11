---
name: pipecorn-sales-navigator
description: "Works with the user's LinkedIn Sales Navigator through Pipecorn: extracts the leads of a Sales Navigator search URL they paste, runs live Sales Navigator searches with relationship and activity filters (2nd-degree, connections of a person, follows your company, posted recently, changed jobs), and creates or updates Sales Navigator account lists. Use when the user mentions Sales Navigator, pastes a /sales/ URL, or wants live LinkedIn data."
---

# Pipecorn × Sales Navigator

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Everything here needs a synced Sales Navigator. Call `pipecorn:get_account_status` first; if `sales_navigator_session_valid` is false, say so, point to the Pipecorn app to resync, and offer the database instead (pipecorn-prospecting).
- Never build a Sales Navigator URL yourself. `search_leads` only takes a URL the user copied from their browser.
- Extraction uses the profile-extraction quota. Confirm the `limit` first.
- Location IDs for live searches come from `pipecorn:search_locations` with `source: 'live'`.

## Workflow

### Extract a pasted search

1. Ask for the search's approximate result count (shown in Sales Navigator) and how many leads they want.
2. `pipecorn:search_leads` with `search_url`, a `name` and `limit`. Poll `pipecorn:get_search`; give the `lead_list_url`.

### Live filtered search

Use `pipecorn:advanced_search_leads` with `live: true` when the user needs filters only Sales Navigator has:
- `relationship`: `F` (1st), `S` (2nd), `O` (3rd+), `A` (group).
- `connections_of_profile`: the 1st-degree connections of one person (great with a champion's profile).
- `follows_your_company`, `viewed_your_profile`, `posted_on_linkedin`, `past_colleague`, `with_shared_experiences`, `recently_changed_jobs: ["RPC"]`.

Always `pipecorn:preview_advanced_search_leads` with the same filters and `live: true` first, then confirm.

### Account lists

- `pipecorn:create_list` with a `name` and `companies` (name + LinkedIn URL or domain): creates the Pipecorn list and a matching Sales Navigator list.
- `pipecorn:update_list` with the list `id` to append companies.
- Poll `pipecorn:get_list` until `FINISHED`; report `companies_not_found`.

A list's `linkedin_id` (from `pipecorn:get_lists`) filters a live lead search via `included_account_lists`.

### Recurring

To re-run a Sales Navigator search on a schedule, hand off to pipecorn-alerts (`create_alert`).

## Gotchas

- Live searches are slower and capped by LinkedIn; keep `limit` reasonable.
- Database and live list IDs differ: database searches use the list `id`, live ones its `linkedin_id`.
- Sales Navigator holds at most 50 saved searches; live alerts use them.
