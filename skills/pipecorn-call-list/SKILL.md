---
name: pipecorn-call-list
description: "Builds a cold-call list: picks the leads worth a phone call, finds their mobile numbers (30 credits each, so the best leads first), writes a short call script per persona, and loads the list into the dialer connected to Pipecorn (Aircall, Ringover, Allo, CloudTalk, JustCall, Nooks…) after confirmation. Use when the user wants to call prospects, build a calling list or fill their dialer."
---

# Pipecorn Call List

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- A mobile costs 30 credits when found, nothing otherwise. Phones are the most expensive data Pipecorn sells: enrich the best leads first, in a budget the user approves.
- Phone enrichment needs each lead's `linkedin_url`.
- Before any push, exclude every lead with an explicit opt-out, suppression or do-not-contact signal, and every lead without a number.
- Before any push, get one explicit confirmation naming the dialer, any campaign or list, and the exact lead count.
- Respect calling rules: tell the user to check the do-not-call registries of the countries they call (e.g. Bloctel in France, TPS in the UK) before dialing. This skill doesn't check them.

## Workflow

### 1. Start from a lead search

Need a `search_id` (from earlier in the conversation, `pipecorn:get_searches`, or a new search through pipecorn-prospecting). Read the leads with `pipecorn:get_search`; note which already carry a phone.

### 2. Prioritize

If the search isn't qualified, qualify it first (pipecorn-qualify, free). Rank the qualified leads for calling: seniority that answers the phone (managers and directors pick up more than C-level), a recent signal (new in role, hiring, growth), and company fit. Propose the top N for the budget.

### 3. Budget and enrich

`pipecorn:get_credits`. Show: "[N] leads without a phone × 30 = up to [cost] credits (only mobiles found are charged). You have [balance]." Offer tiers (top 25 / 50 / 100). On approval, `pipecorn:bulk_enrich_contacts` with `enrichment_type: phone` for those leads only. Wait with `pipecorn:get_job_result`, or `pipecorn:get_bulk_enrichment` on timeout. Report the find rate.

### 4. Call script

Per persona, a 30-second opener:
1. Permission opener ("You weren't expecting my call — can I take 30 seconds to say why I'm calling?").
2. The reason, tied to a fact about their company (from Pipecorn data).
3. One question to open the conversation.
4. Two objection answers ("Send me an email", "We already use X").
5. The ask: a 20-minute meeting with a date.

### 5. Load the dialer

`pipecorn:list_integrations`, keep `category: calling`. None connected → give the list as a table (name, title, company, mobile, LinkedIn, hook) and the link https://app.pipecorn.com/settings/integrations.

Confirm: dialer, the default options Pipecorn applies (add to dialer, campaign, list or tag as set in the app), the exact lead count, and the exclusions. Then `pipecorn:push_to_integration` with `provider`, `search_id`, the confirmed `lead_ids`, and `options` only where the user changed a default. Report `leads_count` and `unknown_lead_ids`.

## Gotchas

- A wrong number? pipecorn-data-hygiene reports it and searches a replacement for free.
- Best calling windows are usually 8–9am and 4–6pm local time of the prospect. Group the list by time zone.
- Numbers already in the user's HubSpot or Salesforce come back free (source `crm`).
