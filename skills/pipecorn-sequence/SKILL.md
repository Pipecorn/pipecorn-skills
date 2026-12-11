---
name: pipecorn-sequence
description: "Designs a multi-step, multi-channel outreach sequence (timing, channels, branches and every message) and, after explicit confirmation, adds the leads to a Lemlist, HeyReach, Instantly or Smartlead campaign connected to Pipecorn. Use when the user wants a cadence or campaign, not a single message (pipecorn-outreach)."
---

# Pipecorn Sequence

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Show the sequence structure (flow + timeline) and get approval before writing the messages.
- 2 to 10 days between touches. Every sequence ends with a breakup touch.
- Personalization fades along the sequence: deep on touch 1, lighter from touch 4.
- Pipecorn adds leads to an existing campaign; it does not create the campaign or its steps. The user pastes the approved copy into their tool, or it is already there.
- Before any push, exclude every contact with an explicit opt-out, suppression, or do-not-contact signal.
- Before any push, require one final explicit confirmation that names the tool, the campaign, and the exact post-suppression lead count.
- Adding leads to an active campaign may start sending right away. Say so in the confirmation.
- Never push implicitly, and never push more leads than the confirmed count.

## Workflow

### 1. Prerequisites

Need a lead search with leads (from pipecorn-prospecting, pipecorn-lookalike, pipecorn-csv…) and either messages from pipecorn-outreach or enough context to write them.

### 2. Intake

Ask: goal, audience seniority, intensity (light: 3–4 emails over 2 weeks; standard: 5 touches email + LinkedIn over 3 weeks; heavy: 6–7 touches with calls over 4 weeks), whether they make calls, and any deadline.

### 3. Design

Present:
- **Flow**: each touch with day and channel, branches for reply (stop), LinkedIn accepted / not accepted, bounce (stop), and the breakup as the last node.
- **Timeline**: touches on a day axis.

Default order: Email → LinkedIn invite → Email → LinkedIn DM → Call/Email → Breakup email. Wait for approval.

### 4. Write every touch

Follow pipecorn-outreach rules per channel. Mark the variables (`{{firstName}}`, `{{companyName}}`, custom hook) using the target tool's syntax.

### 5. Pick the destination

Call `pipecorn:list_integrations` and keep `category: outreach`. None connected → deliver the sequence in chat for copy-paste and tell the user they can connect one at https://app.pipecorn.com/settings/integrations. Then `pipecorn:get_integration_campaigns` for the chosen tool; ask which campaign unless named. For HeyReach, also pick the sender from `linkedin_accounts`.

### 6. Push

Read the leads with `pipecorn:get_search`. Recheck and exclude opted-out, suppressed and do-not-contact leads, and leads without the channel's required data (email for email tools). Present: tool, campaign, eligible lead count, excluded count and why, "the campaign may start sending immediately". Wait for explicit yes.

Immediately before the push, run the suppression check again. If the eligible count changed, stop and ask again with the new count.

Call `pipecorn:push_to_integration` with `provider`, `search_id`, `campaign_id`, the confirmed `lead_ids` (and `linkedin_account_id` for HeyReach). Report `leads_count`, any `unknown_lead_ids`, and that progress shows in the Pipecorn app.

## Gotchas

- Email-only sequences plateau after touch 3. Push for at least one LinkedIn or call touch.
- Lemlist, Instantly and Smartlead need an email per lead; HeyReach needs a LinkedIn URL.
- Omitting `lead_ids` pushes the search's qualified leads. Pass the exact IDs the user confirmed.
