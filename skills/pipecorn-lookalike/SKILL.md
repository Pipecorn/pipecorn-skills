---
name: pipecorn-lookalike
description: "Finds more of what already works: people similar to a best customer or ideal buyer's LinkedIn profile, or companies similar to up to 3 reference accounts. Previews the matches for free, then extracts them after confirmation. Use when the user says 'find more like this', 'lookalikes', or shares a best customer to clone."
---

# Pipecorn Lookalikes

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- People lookalikes need a synced Sales Navigator (live only). Company lookalikes run on the Pipecorn database by default.
- Preview before extracting people. Extraction uses the profile-extraction quota; company lookalikes use the company-import quota.
- Reference profiles and companies come from the user. Never pick them yourself.

## Workflow

### 1. Pick the mode

- A LinkedIn profile URL (`/in/` or `/sales/lead/`) → **people** lookalikes.
- One to three companies (LinkedIn URL, domain or name) → **company** lookalikes.
- Both → run companies first, then people at those companies (pipecorn-prospecting with `included_account_lists`).

### 2a. People

1. `pipecorn:get_account_status`. If `sales_navigator_session_valid` is false, say so and offer the database route: `pipecorn:enrich_lead` on the profile (1 credit), then pipecorn-prospecting with its title, seniority, industry and company size.
2. `pipecorn:preview_lead_lookalikes` with the profile → count, the Sales Navigator search URL, up to 25 samples. Too few? Retry with `extended: true`.
3. Ask how many to extract. Then `pipecorn:find_lead_lookalikes` with the same profile and `limit`. Poll `pipecorn:get_search` with the `search_id` (not `get_job_result`).

### 2b. Companies

1. Resolve each reference to its LinkedIn URL with `pipecorn:enrich_account` if needed (1 credit each).
2. Confirm the import size with the user (company-import quota), then `pipecorn:find_lookalike_companies` with `company_linkedin_url` (one) or `company_linkedin_urls` (up to 3) and a `limit`. "Company not found" → retry with `live: true`.
3. Wait with `pipecorn:get_job_result`.

### 3. Deliver

Show the matches with why they look alike (industry, size, location, title). Offer next steps: decision makers at the companies (pipecorn-org or pipecorn-abm), emails for the people (3 credits each), a Sales Navigator list (pipecorn-sales-navigator).

## Gotchas

- A founder profile makes a poor reference for mid-level buyers: titles drift. Ask for a buyer, not the exec sponsor, when the use case is end users.
- Three references that differ wildly (a startup and an enterprise) blur the match. Suggest one run per segment.
