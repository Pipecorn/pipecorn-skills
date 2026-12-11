---
name: pipecorn-winback
description: "Re-engages closed-lost deals and churned customers: checks what changed since they left (the contact moved or got promoted, new leadership, funding, headcount growth, hiring, stack changes), ranks the accounts worth reopening, finds the right person now, and drafts a win-back message. Use when the user shares lost deals, churned customers, alumni or old opportunities and wants to win them back."
---

# Pipecorn Win-Back

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Start free (headcount, posts), then paid with the cost stated: about 1 credit per account and 1 per contact re-checked.
- Never claim a change you didn't see in a tool result.
- A churned customer may have left for a reason the user knows (price, product gap, bad experience). Ask, and use it.
- Respect any request not to be contacted again, from the CRM or the user.

## Workflow

### 1. Intake

Collect, per account: company (domain or LinkedIn URL), the contact(s) at the time (LinkedIn URL or name), when it was lost or churned, and why. From a CSV, a CRM export, or a pasted list.

### 2. What changed

Per account, cheapest first:
1. `pipecorn:enrich_account` (1 credit) → current size and `company_linkedin_id`.
2. `pipecorn:get_headcount` (free) → growth since the loss date; departments that grew.
3. `pipecorn:extract_posts` on the company page (free) → launches, funding, reorganizations.
4. Per original contact, `pipecorn:enrich_lead` (1 credit) → still there? same title? promoted?
5. Optional, ask first: `pipecorn:get_company_hiring` (1 credit per job), `pipecorn:get_company_stack` (3 credits) to see if they bought a competitor or dropped it.

### 3. Rank

| Trigger | Play |
|---|---|
| Contact left; a new person holds the role | Fresh start with the new owner |
| Contact promoted | Bigger scope; revisit with the new mandate |
| The team that would use the product grew > 15% | The pain is bigger now |
| Hiring for the role the product supports | Same |
| Funding since the loss | Budget unlocked |
| Uses a competitor now | Timing: renewal, comparison |
| Nothing changed | Park; set an alert |

Lost on price with new funding, or lost on a gap the product has since closed, ranks highest.

### 4. Find who to talk to

For "new person in the role", `pipecorn:search_leads_in_company` with the role's titles (`limit` 1–3). For contacts who moved to another company, the new company is a lead too: hand over to pipecorn-champion-tracking.

### 5. Draft

Per account, a short message: acknowledge the history honestly, name the change you saw, say what's different on the user's side, ask a low-commitment question. Never pretend the old conversation didn't happen.

### 6. Keep watching

Offer `pipecorn:track_job_changes` on all the old contacts (1 credit per change reported) and a company signal alert on the parked accounts (pipecorn-growth-signals).

## Gotchas

- Less than 3 months since the loss is usually too soon unless something big changed.
- Churned customers who left on bad terms need a human touch; flag them instead of drafting.
