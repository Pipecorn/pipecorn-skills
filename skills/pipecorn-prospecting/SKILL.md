---
name: pipecorn-prospecting
description: "Builds a B2B lead list from an ICP (job title, seniority, industry, location, company size) with Pipecorn: free preview first, then extraction, then email and phone enrichment once the user approves the cost. Use when the user wants prospects, leads or contacts matching a profile. Not for a file of known contacts (pipecorn-csv), people like one profile (pipecorn-lookalike) or one company's team (pipecorn-org)."
---

# Pipecorn Prospecting

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Preview is free; extraction uses the profile-extraction quota; enrichment spends credits. Never extract or enrich before the user has seen the preview count.
- Resolve every location, industry and persona to IDs first. Never guess an ID.
- Search the Pipecorn database by default. Use `live: true` only when the user asks for Sales Navigator.
- If the title is vague and there is no company size or industry, ask for one: the results swing too widely otherwise.
- Enrich emails by default. Phones cost 30 credits each, so ask before adding them.
- Never invent contacts. Report missing emails or phones as not found.

## Workflow

### 1. Translate the ICP into filters

Map the request to `job_titles` (or a saved `persona_id` from `pipecorn:list_personas`), `seniority_levels`, `functions`, `included_locations`, `company_headquarters`, `included_industries`, `company_size`, `company_type`, `keyword`. Add `excluded_job_titles` for obvious noise ("assistant", "intern") when the title is broad.

Resolve IDs: `pipecorn:search_locations` (one place per call), `pipecorn:search_industries`. "SaaS" or "AI" are not industries: use `keyword` or the closest LinkedIn industry. Industry codes are not a substitute for titles, industries and keywords (see Building a list in the reference). If the user has a saved persona or described their method earlier, start from it.

### 2. Preview

Call `pipecorn:preview_advanced_search_leads` with the filters. Show: the filters used in one line, total count, 5–10 sample leads (name, title, company, location), and how much daily extraction quota the run would use.

- Count far above the request → propose tighter filters or a `limit`.
- Count below the request → say so, and suggest 2–3 broader variations (title synonyms, wider location, adjacent industry).
- Samples off-target → fix the filters yourself, preview again and say what you changed, before going further.

### 3. Extract

After the user approves the segment, call `pipecorn:advanced_search_leads` with the same filters and the agreed `limit`. Give the expected duration (~`limit / 2500 × 10` min, min 1) and the `lead_list_url`. Wait with `pipecorn:get_job_result`.

### 4. Enrich

Call `pipecorn:get_credits`. Count leads that already have an email or phone in the results: those cost nothing. Show: "[N] leads need an email, about [N × 3] credits at most (only found emails are charged). You have [balance]. Proceed?" Ask separately for phones.

On approval, call `pipecorn:bulk_enrich_contacts` with `enrichment_type: email` (and a second call with `phone` if approved), passing `firstname`, `lastname`, `company_name` or `domain`, and `linkedin_url`. Wait with `pipecorn:get_job_result`; fall back to `pipecorn:get_bulk_enrichment` if it times out.

### 5. Deliver

Present a table: Name, Title, Company, Size, Location, LinkedIn, Email, Phone. Give the `lead_list_url` for the full list in the app. Offer next steps: qualify against the ICP (pipecorn-qualify), write outreach (pipecorn-outreach), push to a CRM or sequencer (pipecorn-crm, pipecorn-sequence).

## Gotchas

- `persona_id` and `job_titles` together answer 422. Pick one.
- Location IDs from `source: 'live'` return zero results on the database without an error.
- `get_search` returns 500 leads per page. Read further pages only when the user needs them; export big lists from the app.
- The lead list appears in the app under Leads → "API exports", not "My Lists".
