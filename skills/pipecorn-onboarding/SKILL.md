---
name: pipecorn-onboarding
description: "Gets a new Pipecorn user to a first result: checks the account (plan, credits, quotas, LinkedIn and Sales Navigator sync, connected CRM and outreach tools, saved personas and alerts), fixes what blocks them, and runs a first play matched to their goal. Use when the user is new to Pipecorn, asks how to start, what Pipecorn can do, or whether their account is set up."
---

# Pipecorn Onboarding

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- The checks are free. The first play follows its own skill's previews and confirmations.
- Don't list all 69 tools. Show the 3 plays that fit the user's goal.
- Settings that need the app (connecting a tool, syncing Sales Navigator, buying credits) are links, not actions: this server can't change them.

## Workflow

### 1. Health check (free)

Run together:
- `pipecorn:get_account_status` → email, plan, `linkedin_session_valid`, `sales_navigator_session_valid`.
- `pipecorn:get_credits` → balance and quotas.
- `pipecorn:list_integrations` → connected CRMs, outreach tools, dialers; `ready: false` ones.
- `pipecorn:list_personas` → saved personas.
- `pipecorn:list_alerts` → running alerts.

### 2. Report

| Check | Status | Unlocks | Fix |
|---|---|---|---|
| Credits | n | enrichment, signals | top up: https://app.pipecorn.com/settings/subscriptions/credits |
| Sales Navigator | ✓/✗ | lookalike people, warm intros, live search, growth, alerts on searches | sync it in the Pipecorn app |
| CRM | name / none / mapping unfinished | push leads | https://app.pipecorn.com/settings/integrations |
| Outreach / dialer | … | sequences, call lists | same |
| Personas | n | one-click searches | pipecorn-icp |
| Alerts | n | daily signals | pipecorn-new-hires, pipecorn-champion-tracking… |

Not having Sales Navigator is fine: the Pipecorn database covers search, enrichment and most signals.

### 3. Goal → first play

Ask one question: what do they want this week? Map it:
- "Pipeline fast" → pipecorn-prospecting on one tight segment, 25 leads, emails only.
- "Know my market" → pipecorn-tam (free).
- "Use what I have" → pipecorn-csv on their list, or pipecorn-champion-tracking on their customers.
- "Timing" → pipecorn-hiring-signals or pipecorn-new-hires.
- "Warm" → pipecorn-warm-intros (Sales Navigator).

Run it end to end, small, so they see a real result in minutes.

### 4. Make it stick

Suggest: save the ICP as a persona (pipecorn-icp), one alert on their best signal, and a daily routine (pipecorn-daily-leads).

## Gotchas

- An MCP 401 means the client isn't signed in, or an API key was put in `Authorization`. Point to https://docs.pipecorn.com/mcp/overview.
- Workspace keys see every member's alerts; personal keys only the user's.
