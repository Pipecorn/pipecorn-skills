---
name: pipecorn-crm
description: "Pushes a Pipecorn lead search's qualified or selected leads to the CRM, outreach tool or dialer connected to the user's Pipecorn account (HubSpot, Salesforce, Pipedrive, Attio, Zoho, Lemlist, HeyReach, Instantly, Smartlead, Aircall, Ringover, Allo, CloudTalk, JustCall…), after explicit confirmation. Use when the user says push, sync, send or add these leads to a tool."
---

# Pipecorn CRM & Integrations Push

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Pipecorn pushes only to tools connected in the Pipecorn app. This skill cannot connect a new tool: send the user to https://app.pipecorn.com/settings/integrations.
- A push creates or updates CRM records, adds leads to an outreach campaign (which may start messaging them), or adds them to a dialer. It cannot be undone from here.
- Before any push, exclude every lead with an explicit opt-out, suppression or do-not-contact signal.
- Before any push, get one explicit confirmation naming the tool, the campaign or list if any, and the exact lead count.
- Pushing is free: no credits, no quota.

## Workflow

### 1. Find the leads

Need a `search_id`: from earlier in the conversation, or `pipecorn:get_searches` (most recent first). Read the leads with `pipecorn:get_search`.

Default selection is the search's qualified leads (for a CRM: those with a deliverable email or a found phone). If the user wants specific leads, collect their `lead.id`. If the search hasn't been qualified yet, offer pipecorn-qualify first.

### 2. Pick the destination

`pipecorn:list_integrations`. Match the tool the user named to a `provider` key.

- Not listed → it isn't connected. Say so and give the settings link.
- `ready: false` → a CRM still needs its field mapping finished in the app. Stop and say so.
- `requires_campaign: true` → `pipecorn:get_integration_campaigns`, and ask which campaign. HeyReach also needs the sender from `linkedin_accounts` (or the default).
- `can_create_list: true` (HubSpot, Attio) → ask whether to also put the records in a CRM list named after the search.
- Dialers: mention the options Pipecorn pre-fills (add to dialer / campaign / list) and change them only on request.

### 3. Check readiness

Count leads missing what the destination needs: email for Lemlist, Instantly and Smartlead; LinkedIn URL for HeyReach; phone for dialers. Offer enrichment for them (pipecorn-csv rules, 3 credits per email, 30 per mobile) or leave them out.

### 4. Confirm

"Push [N] leads from '[search name]' to [tool] [campaign/list]. [Outreach: the campaign may start contacting them right away.] [M] leads excluded: [reasons]. Go?"

### 5. Push

`pipecorn:push_to_integration` with `provider`, `search_id`, and `lead_ids` when the user picked leads, plus `campaign_id`, `linkedin_account_id`, `create_list` or `options` as decided. Report `status: queued`, `leads_count`, any `unknown_lead_ids`, and that progress shows in the Pipecorn app.

## Gotchas

- CRM records are created or updated by the field mapping set in the app; this skill doesn't change the mapping.
- Pipecorn already reuses emails and phones held in HubSpot or Salesforce for free during enrichment. Re-enriching a CRM contact needs `skip_crm: true` and the user's explicit request.
- Without `lead_ids`, the push takes the search's qualified leads, not all leads.
