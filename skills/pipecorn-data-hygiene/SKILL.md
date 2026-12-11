---
name: pipecorn-data-hygiene
description: "Cleans contact data before it is used: verifies email deliverability of addresses the user already has, reports wrong emails or phones that Pipecorn returned and finds free replacements, and refreshes stale records. Use when the user asks to verify emails, clean a list, reduce bounces, or says an email or phone is wrong."
---

# Pipecorn Data Hygiene

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- `verify_email` costs 1 credit per check (free when `unknown`), 60 per minute: run them one after the other, never in parallel. Check `pipecorn:get_credits` and confirm before a batch.
- Emails from Pipecorn enrichment are already verified. Don't re-verify them.
- Report a wrong value only when the user says it is wrong. Reporting and the replacement search are free.
- Never "fix" an address by hand (adding or removing letters, guessing a pattern). Only a tool result counts.

## Workflow

### Verify a list

1. Collect the addresses; drop duplicates and obvious syntax errors (report them).
2. Confirm: "[N] verifications, up to [N] credits."
3. For each, `pipecorn:verify_email`. If `pending`, read it later with `pipecorn:get_email_verification` and the `verification_id` instead of starting again. `failed` means the credits ran out: stop.
4. Report by `deliverability`:
   - `deliverable` → safe to send.
   - `catch_all` → the domain accepts everything; this address can't be confirmed. Send carefully, low volume.
   - `undeliverable` → don't send. Offer to find the right email (enrichment, 3 credits if found).
   - `unknown` → free; retry later.
   Flag `disposable`, `role_based` (info@, sales@) and `free_provider` addresses.

### A wrong email or phone

- Email: `pipecorn:report_wrong_email` with the LinkedIn URL, the email exactly as returned, and the reason (`bounced`, `invalid_address`, `wrong_domain`, `wrong_person`). Phone: `pipecorn:report_wrong_phone` with the LinkedIn URL, the number and the reason (`wrong_person`, `disconnected`).
- Default searches a replacement for free (`replacement: searching` → poll `pipecorn:get_contact_enrichment`). With `find_replacement: false` the credits are refunded unless another value is left (`credits_refunded`).

### Refresh stale contacts

For contacts older than 6 months, check who still holds the role (`pipecorn:enrich_lead`, 1 credit) before re-enriching. Re-enriching a contact whose value lives in the user's CRM needs `skip_crm: true` and their explicit request.

## Gotchas

- A hard bounce is final: never send to that address again.
- `catch_all` is common at large companies. It doesn't mean wrong, just unconfirmable.
- Personal email searches need the personal-email opt-in on the account.
