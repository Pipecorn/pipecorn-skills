---
name: pipecorn-alerts
description: "Manages the user's Pipecorn alerts and turns their runs into a digest: lists alerts, shows what's new since the last check across new hires, job changes, social listening, hiring, tech stack, company signals and Sales Navigator search alerts, creates a recurring alert on a Sales Navigator search, and deletes alerts after confirmation. Use when the user asks what's new, for their signals digest, or to set up, review or clean up alerts."
---

# Pipecorn Alerts

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Reading alerts and runs is free. Every run spends credits (1 per lead or company delivered, 3 for hiring and stack companies), and the alert switches off when credits run out.
- Specialized alerts are created by their skills: new hires (pipecorn-new-hires), job changes (pipecorn-champion-tracking), social listening (pipecorn-social-selling), hiring (pipecorn-hiring-signals), stack (pipecorn-tech-stack), company signals (pipecorn-growth-signals). This skill creates Sales Navigator search alerts.
- `delete_alert` is permanent and also deletes the Sales Navigator saved search. Confirm each deletion explicitly.

## Workflow

### Digest: "what's new?"

1. `pipecorn:list_alerts` (`active: true` unless asked otherwise).
2. For each alert, `pipecorn:get_alert` with `since` set to the user's last check (ask, or default to 7 days ago). Keep each response's `checked_at` for next time.
3. For each new finished run: lead runs → `pipecorn:get_search`; company runs → `pipecorn:get_list`.
4. Write one digest grouped by alert: count of new items, the 3–5 most relevant (ICP fit, seniority, company size), and a suggested action for each (reach out, research, push to CRM).
5. Close with health: alerts turned off (likely out of credits; top up at https://app.pipecorn.com/settings/subscriptions/credits), alerts with no results for a month (filters too narrow), and the credit balance from `pipecorn:get_credits`.

### Create a Sales Navigator search alert

Needs a Sales Navigator search URL pasted by the user and a synced Sales Navigator (`pipecorn:get_account_status`). Ask, in a separate turn, whether to deliver everything that matches today or only results new from now (`skip_first_run`). Confirm `frequency` (daily, weekly, monthly), `max_results` per run, the expected credits per run, and an optional `webhook_url`. Then `pipecorn:create_alert` with a clear `name`.

### Clean up

`pipecorn:list_alerts` → show each alert with type, frequency, active, last run. Suggest deleting duplicates and dead alerts. Delete with `pipecorn:delete_alert` only after the user confirms the exact alerts by name. Finished runs stay readable after deletion.

## Gotchas

- Right after creating an alert, use the id the create call returned; don't list to find it.
- Sales Navigator caps saved searches at 50; live alerts use them.
- With a workspace key, the list includes every member's alerts. Don't delete a teammate's alert without saying whose it is.
