---
name: pipecorn-org
description: "Maps a target company's team: departments and their headcount trends, the decision makers, champions and users for the user's offer, and who to contact first. Use when the user asks who to talk to at a company, for an org chart, or for the buying committee of one account. For many accounts at once use pipecorn-abm."
---

# Pipecorn Org Mapping

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Resolve the company first: `search_leads_in_company` needs the numeric `company_linkedin_id`.
- Extracting leads uses the profile-extraction quota. Size the extraction before running it on a large company.
- The org chart is inferred from titles and seniority, not from a real reporting line. Say so.
- Enrichment is optional and confirmed separately.

## Workflow

### 1. Resolve the company

`pipecorn:enrich_account` with the LinkedIn URL, domain or name (1 credit). Note `company_linkedin_id`, size and industry.

### 2. Understand the shape (free)

`pipecorn:get_headcount` with the ID: headcount per department and its 3/6/12-month change. Flag departments growing over 15% (budget, new projects) or shrinking.

### 3. Define the buying committee

Ask what the user sells, or infer it from the conversation. Propose roles:
- **Economic buyer**: VP/C-level owning the budget.
- **Champion**: Head of / Director feeling the pain daily.
- **Users**: managers and individual contributors.
- **Blockers**: Procurement, Security, IT, Legal as relevant.

Translate each into `job_titles` (with `seniority_levels` where useful).

### 4. Extract the people

Call `pipecorn:search_leads_in_company` with `company_linkedin_id` and the `job_titles` (and `limit`). For a full employee list pass `job_titles: [""]`, but only on companies under ~200 people or with the user's approval. Poll `pipecorn:get_search`.

### 5. Present the map

Group by department, then seniority. For each person: name, title, time in role, location, LinkedIn. Mark the 3 people to contact first and why (role fit, recent arrival, active on LinkedIn).

### 6. Next steps

Offer: warm paths to the top 3 (pipecorn-warm-intros), emails for the selected people (3 credits each), outreach (pipecorn-outreach), or push to a CRM (pipecorn-crm).

## Gotchas

- Large companies have many lookalike titles ("Head of Sales EMEA", "Head of Sales France"). Add a location filter rather than extracting everyone.
- New joiners (under 6 months) are often the best entry points: they are building their stack.
- Subsidiaries often have their own LinkedIn page and ID. Check which one the user means.
