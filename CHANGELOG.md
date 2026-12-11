# Changelog

## 1.0.1 — 2026-12-11

- New "Building a list" defaults in the shared reference: combine industries, keywords, size and location (plus titles and seniority for people), use NAICS or NAF codes only when asked or next to those filters, start from saved personas, show the filters with the preview, and fix off-target samples without asking the user to.
- `pipecorn-account-list` and `pipecorn-prospecting` apply them. A user reported that, with the MCP alone, the agent built company lists on NAICS codes only and had to be taught the method each time.

## 1.0.0 — 2026-12-11

First release.

- Pipecorn MCP server (`https://mcp.pipecorn.com/mcp`) packaged as a Claude Code plugin and marketplace, an Agent Plugins 1.0 package (Cursor, Hermes), a Gemini CLI extension, and Codex/ChatGPT skill folders.
- 27 skills: prospecting, account list, TAM sizing, lookalikes, org mapping, Sales Navigator, talent sourcing, tech stack, hiring signals, growth signals, new hires, champion tracking, social selling, competitor conquest, alerts, account research, meeting prep, warm intros, inbound qualification, ICP and personas, lead qualification, CSV enrichment, data hygiene, outreach, sequences, CRM push and ABM.
- Shared Pipecorn reference (credits vs quotas, async patterns, ID resolution, errors, opt-out) synced into every skill.
- Trigger evals for every skill and distribution contract tests.
