---
name: pipecorn-champion-tracking
description: "Tracks job changes of up to 10,000 known contacts (champions, happy customers, power users, past buyers) with a recurring Pipecorn alert, then turns each move into a warm opportunity at their new company. Use when the user wants to know when contacts change jobs or get promoted, or asks to follow champions or past customers."
---

# Pipecorn Champion Tracking

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Creating the alert is free; each reported job change costs 1 credit. It uses an alert slot.
- Each contact needs a `linkedin_url`, or `first_name` + `last_name` + `company_name`. Unmatched contacts aren't tracked: report how many.
- The first check reports moves from the last 90 days, then one check every 30 days.
- Confirm the contact count and the expected spend before creating the alert.

## Workflow

### 1. Collect contacts

From a CSV or a CRM export the user provides, a Pipecorn lead search (`pipecorn:get_search`), or a pasted list. Deduplicate. Ask which group they are (champions, customers' users, lost deals, alumni): it sets the play later.

### 2. Create the alert

Show: contact count, "1 credit per job change reported", first check covers the last 90 days. On approval, `pipecorn:track_job_changes` with `contacts` (≤ 10,000 per call; batch beyond), a clear `name` ("Champions – customers 2026"), and a `webhook_url` if the user wants moves in their own system. Keep the returned alert id.

### 3. Read the moves

`pipecorn:get_alert` with the id (pass `since` with the last `checked_at` to see only new runs). Each run is a lead search: read it with `pipecorn:get_search`. Each lead has `hire_type`: `new_hire` (new company) or `promoted` (same company).

### 4. Act on each move

- **New company**: `pipecorn:enrich_account` on the new employer → is it in the ICP? If yes, it's a warm opportunity: congratulate, then reintroduce in their first 90 days.
- **Promoted**: bigger budget and scope at an existing account → expansion conversation.
- **Their replacement** at the old company: pipecorn-org on the old account to find who took the seat; the account is at risk.

Draft messages with pipecorn-outreach; push to the CRM with pipecorn-crm.

## Gotchas

- The first weeks in a new job are the window: they are building their stack and want quick wins.
- Matching runs in the background after creation; the first run can take a while. Check back rather than recreating the alert.
- `track_job_changes` is for known people. To find strangers who just started a role, use pipecorn-new-hires.
