---
name: pipecorn-daily-leads
description: "Builds today's prioritized short list of people to contact (20 by default) from everything Pipecorn's alerts delivered since the last check — new hires, job changes, post engagers, hiring, stack and funding signals — with the reason to reach out now and a first line for each. Use when the user asks who to contact today, for their daily leads, morning list or 'Daily 20'."
---

# Pipecorn Daily Leads

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Reading alerts and runs is free. Enrichment for the short list is optional and confirmed.
- Every lead on the list has a dated, real signal from a tool result. No signal, no slot.
- Exclude leads with an opt-out or do-not-contact signal, and leads already contacted if the user says so (a CRM or a previous list).
- Short beats complete: 20 leads the user will actually contact.

## Workflow

### 1. Collect signals

1. `pipecorn:list_alerts` with `active: true`.
2. For each, `pipecorn:get_alert` with `since` = the last check (ask, or 24 hours ago; Monday: since Friday). Keep `checked_at` for tomorrow.
3. Read each new finished run: lead runs with `pipecorn:get_search`, company runs with `pipecorn:get_list`.
4. No alerts? Say so and offer to create the ones that fit the ICP (pipecorn-new-hires, pipecorn-champion-tracking, pipecorn-social-selling, pipecorn-hiring-signals).

### 2. Turn companies into people

For company signals (hiring, stack, funding, growth), pick the best 3–5 companies and find one decision maker each with `pipecorn:search_leads_in_company` (`limit` 1–3, profile-extraction quota). Ask before extracting if there are more than 5.

### 3. Score

Rank by signal strength, then fit:

| Signal | Weight |
|---|---|
| Champion or past customer changed jobs | highest |
| New hire in the buyer role, < 90 days | high |
| Commented on a relevant post | high |
| Company hiring for the problem the user solves | medium |
| Funding, growth, stack change | medium |
| Liked a post | low |

Tie-break on ICP fit (persona from `pipecorn:list_personas` if any) and seniority.

### 4. Present

A numbered list of the top 20: name, title, company, signal + date, why now (one line), suggested channel, a first line to send. Then "also worth a look" with the next 10, one line each.

### 5. Next

Offer: emails for the list (3 credits per email found), qualification of the source searches (pipecorn-qualify), full messages (pipecorn-outreach), a push to the CRM or sequencer (pipecorn-crm). Suggest scheduling the digest daily if the user's client supports scheduled tasks.

## Gotchas

- An alert that went quiet may have run out of credits (alerts switch off at a zero balance). Mention it.
- The same person can appear in several runs. Merge them and stack the signals.
- Leads delivered by runs already cost 1 credit each; don't re-enrich their profile.
