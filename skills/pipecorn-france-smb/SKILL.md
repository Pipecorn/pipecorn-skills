---
name: pipecorn-france-smb
description: "Prospects French companies with French identifiers: NAF activity codes, SIREN/SIRET numbers, region and department, size and boolean keywords, on the Pipecorn database. Builds the company list, finds the dirigeant or the right buyer, and enriches them, with French-language outreach. Use when the user targets French companies, SMBs, TPE/PME/ETI, mentions a NAF/APE code, a SIREN/SIRET or a French region."
---

# Pipecorn France SMB

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- NAF codes and SIRENs work on the Pipecorn database only (no `live: true`).
- NAF codes keep their dot (`62.01Z`). A parent code matches all its descendants (`62` covers every software and IT services subclass).
- Preview before importing (company-import quota) and before extracting people (profile-extraction quota). Enrichment is confirmed separately.
- Never guess a NAF code or a SIREN. Ask, or derive the NAF code from the activity with the user's agreement.

## Workflow

### 1. Define the target

- Activity: `industry_codes` with `system: naf_rev2` and the codes (e.g. `{"system":"naf_rev2","code":"43.22A"}` for plumbers, `"69.20Z"` for accountants). Exclusions with `excluded_industry_codes`.
- Known companies: `legal_ids` with `{"type":"siren","value":"…"}` (up to 1,000; a SIRET is accepted and reduced to its SIREN).
- Where: `included_locations` from `pipecorn:search_locations` (region, department or city, one per call).
- Size: TPE ≈ `min_headcount` 1 – `max_headcount` 10, PME ≈ 10–249, ETI ≈ 250–4,999.
- Refine with a boolean `keyword`: `("logiciel" OR "SaaS") AND NOT "agence"`.

### 2. Preview and import

`pipecorn:preview_search_accounts` → count and samples. Small businesses often have no LinkedIn page: say how many samples lack one. On approval, `pipecorn:search_accounts` with the agreed `limit`, then `pipecorn:get_job_result`.

### 3. Find the decision maker

In a TPE/PME the buyer is usually the dirigeant. Titles: `Gérant`, `Président`, `Directeur général`, `Fondateur`, `CEO`, plus the functional buyer if the user sells to a department (`Directeur administratif et financier`, `Responsable RH`…).

Save the companies as a list (`pipecorn:create_list` with `live: false`), then `pipecorn:preview_advanced_search_leads` with `included_account_lists` and the titles, then `pipecorn:advanced_search_leads` after confirmation. For a handful of companies, `pipecorn:search_leads_in_company` instead.

### 4. Enrich

Emails at 3 credits each when found; mobiles at 30, ask first. Before calling, remind the user to check their own phone-prospecting compliance (Pipecorn's guide: https://pipecorn.com/gdpr-phone-prospecting).

### 5. Outreach in French

Hand off to pipecorn-outreach with French as the language, "vous", short sentences, and a local reference (city, region, sector federation) as the hook.

## Gotchas

- Many TPE have no LinkedIn presence; the company import can succeed while the people search finds nobody. Set expectations from the preview.
- A NAF code describes the registered activity, not always the real one. Check samples.
- Holding companies (`70.10Z`) and SCI (`68.20B`) pollute many searches; exclude them unless targeted.
