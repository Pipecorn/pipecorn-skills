---
name: pipecorn-competitor-conquest
description: "Builds a competitive displacement plan against a named competitor: companies using the competitor's product (tech stack), people following the competitor's LinkedIn page, and people engaging with the competitor's posts, then the angle and messaging to switch them. Use when the user names a competitor and wants its customers, followers or audience."
---

# Pipecorn Competitor Conquest

See [references/pipecorn-reference.md](references/pipecorn-reference.md) for tool names, costs, async patterns and business rules.

## Rules

- Three sources with different costs. Preview each and get one approval per source:
  - Stack users: 3 credits per company imported.
  - Page followers: 1 credit per follower, 1,000 credits minimum per extraction (Growth plan, LinkedIn connected).
  - Post engagers: profile-extraction quota.
- Never make claims about the competitor that aren't backed by the user. Positioning comes from them.
- Followers and engagers include the competitor's employees, partners and fans. Filter them out.

## Workflow

### 1. Intake

Competitor name, its LinkedIn page and domain, what it's weak at (from the user), the user's ICP, and the budget.

### 2. Companies using the competitor

`pipecorn:search_technologies` for the competitor's product. If it has a slug: `pipecorn:preview_search_accounts_by_stack` with `stacks: [slug]` and ICP filters → count and samples. If it's not detectable, say so and skip.

### 3. Competitor's followers

`pipecorn:preview_competitor_followers` with the company LinkedIn URL → follower count, credits per follower, minimum, estimate. Ask how many to extract.

### 4. Competitor's audience

`pipecorn:extract_posts` on the competitor's page (free) → pick 1–3 posts with strong engagement from buyers. Their engagers can be extracted via pipecorn-social-selling.

### 5. Plan and confirm

Present the three pools with count and cost, and recommend an order (usually stack users first: they're confirmed customers). Wait for approval per pool, then run:
- `pipecorn:search_accounts_by_stack` → `pipecorn:get_job_result`.
- `pipecorn:extract_competitor_followers` with `company_linkedin_url`, `limit` → `pipecorn:get_search`.
- `pipecorn:extract_post_engagers` with `exclude_people_from_same_company: true` → `pipecorn:get_search`.

### 6. Angle

For each pool, a different hook: customers (switching pain, contract renewal timing), followers (evaluating the category), engagers (the topic they engaged with). Hand off to pipecorn-outreach or pipecorn-sequence. Suggest `pipecorn:create_stack_alert` to catch new adopters (pipecorn-tech-stack).

## Gotchas

- Many followers are job seekers and students. Qualify before enriching (pipecorn-qualify).
- Never mention "we saw you follow [competitor]" in copy.
- A company just signed with the competitor rarely switches within a year; prefer long-time users.
