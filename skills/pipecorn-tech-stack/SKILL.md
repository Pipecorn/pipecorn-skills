---
name: pipecorn-tech-stack
description: "Technographic prospecting with Pipecorn: finds companies that use (or don't use) given technologies, such as a competitor's tool, a complementary product or a platform the user integrates with; looks up one company's stack; and can set an alert for companies that newly adopt a technology. Use for 'companies using X', competitive displacement, or integration-led targeting."
---

# Pipecorn Tech Stack

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Resolve every technology to its slug with `pipecorn:search_technologies`, one name per call. Never guess a slug.
- Preview before importing. Importing costs 3 credits per company; a stack lookup on one company costs 3 credits.
- `search_technologies` (name → slug) and `get_company_stack` (company → technologies) do opposite things.

## Workflow

### 1. Pick the job

- "Which companies use X?" → stack search (step 2).
- "What does [company] use?" → `pipecorn:get_company_stack` with domain, name or LinkedIn URL (3 credits, confirm first). Group the result by category and flag competitors and complements of the user's product.
- "Tell me when companies start using X" → stack alert (step 4).

### 2. Stack search

1. Resolve slugs: `pipecorn:search_technologies` for each tool. Show the matches when a name is ambiguous.
2. Build filters: `stacks`, `stack_match` (`all` = every listed tool, `any` = at least one), `excluded_stacks` (e.g. uses Salesforce but not Outreach), `countries`, `included_industries`, `company_size`.
3. `pipecorn:preview_search_accounts_by_stack` → exact count and 25 samples with the technologies detected.
4. `pipecorn:get_credits`. Confirm: "[limit] companies × 3 = [cost] credits. You have [balance]."
5. `pipecorn:search_accounts_by_stack` with the same filters, `limit` and a `name`. Wait with `pipecorn:get_job_result`.

### 3. Deliver

Table: company, domain, size, country, matched technologies. Suggest the angle per group (replace competitor X; integrate with Y; fill gap Z). Offer decision makers at these accounts (pipecorn-prospecting with the list, or pipecorn-abm).

### 4. Stack alert (optional)

`pipecorn:create_stack_alert` with the same filters: each run adds companies that newly match, 3 credits each, starting from now. Needs the Growth plan and counts against the alert limit. Confirm the expected spend before creating it. Read runs later with pipecorn-alerts.

## Gotchas

- Stack detection covers web-visible tools best (website, marketing, analytics, payments). Back-office tools are under-detected: say so.
- `stack_match: all` with many tools shrinks results fast. Start with `any` and narrow.
