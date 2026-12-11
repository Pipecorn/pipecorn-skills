---
name: pipecorn-warm-intros
description: "Finds warm introduction paths through the user's LinkedIn network: who among their 1st-degree connections can introduce them to a target person, which decision makers at a target company they can reach and through whom, and which former colleagues of a connection are worth meeting. Free; needs a connected Sales Navigator. Use when the user asks for a warm intro, mutual connections, or who they know at a company."
---

# Pipecorn Warm Intros

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- All three tools are free and need a connected Sales Navigator. Call `pipecorn:get_account_status` first; if `sales_navigator_session_valid` is false, say so and stop.
- Rank by the `relationship_strength` the tools return and quote LinkedIn's reason. Never invent a relationship.
- An intro request costs the connector social capital. Suggest at most the 2–3 strongest paths.

## Workflow

### 1. Pick the question

- "Who can introduce me to [person]?" → `pipecorn:find_connections` with the target's LinkedIn URL. Add `spotlights` (same company, same school, same group) for more paths.
- "Who do I know at [company]?" → `pipecorn:find_account_warm_intros` with `company_linkedin_id` (from `pipecorn:enrich_account`) and either `persona_id` or `job_titles`. Keep `limit` ≤ 10. Wait with `pipecorn:get_job_result`.
- "Who could [my connection] introduce me to?" → `pipecorn:find_warm_intros` with the connection's LinkedIn URL (must be 1st-degree) and `persona_id` or `job_titles`.

### 2. Present the paths

For each target: the best connectors, strongest first, with level (strong / medium / weak), the reason ("You both know Ada", "Worked together at Stripe for 26 months, same city"), and the shared experiences.

### 3. Draft the ask

Write a short forwardable intro request for the strongest path:
1. A note to the connector: why this person, why now, an easy out.
2. A 3-line blurb they can forward as-is: who the user is, the specific reason to talk, the ask.

## Gotchas

- `find_warm_intros` fails when the person isn't a 1st-degree connection of the user.
- `persona_id` and `job_titles` together are rejected. Pick one.
- A "weak" path through a recent connection is often worse than a cold message. Say so.
- A target with no path: fall back to pipecorn-outreach, mentioning a shared employer or school if one exists.
