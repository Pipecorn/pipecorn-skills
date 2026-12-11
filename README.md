# Pipecorn skills — B2B sales intelligence for AI agents

[Pipecorn](https://pipecorn.com) finds B2B companies and people, enriches verified work emails and mobile numbers through a waterfall of 100+ data providers, and surfaces buying signals: hiring, funding, headcount growth, job changes, tech stack and LinkedIn engagement.

This repository is the official Pipecorn integration for AI agents: the remote Pipecorn MCP server plus **34 guided skills** that turn its 69 tools into complete go-to-market workflows. It installs as a Claude Code plugin, a Cursor or Agent Plugins package, a Gemini CLI extension, or a Codex/ChatGPT skill set.

## Install

### Claude web and desktop

Add `https://mcp.pipecorn.com/mcp` as a custom connector (Settings → Connectors), sign in with your Pipecorn account, then upload the skills you want from `skills/` (Settings → Capabilities → Skills). Start a chat and ask Claude to check your Pipecorn credits.

### Claude Code

Install the plugin to connect the MCP server and add the 34 skills:

```
/plugin marketplace add Pipecorn/pipecorn-skills
```

```
/plugin install pipecorn@pipecorn
```

Run `/mcp` and sign in to `pipecorn` with OAuth on first use. Prefer an API key? Create one at https://app.pipecorn.com/settings/apis/keys and replace the plugin's server with:

```bash
claude mcp add --transport http pipecorn https://mcp.pipecorn.com/mcp --header "X-API-Key: YOUR-API-KEY"
```

### Cursor

Cursor loads root Agent Plugins from `~/.cursor/plugins/local`. Clone this repository directly into it:

```bash
git clone https://github.com/Pipecorn/pipecorn-skills ~/.cursor/plugins/local/pipecorn
```

Alternatively, copy the complete repository into `~/.cursor/plugins/local/pipecorn`. Restart Cursor or run `Developer: Reload Window`, then check that the 34 skills and the `pipecorn` MCP server appear.

### Gemini CLI

```bash
gemini extensions install https://github.com/Pipecorn/pipecorn-skills
```

Gemini CLI loads the remote MCP server and the skills. Authenticate with Pipecorn on the first MCP connection. Antigravity CLI can convert the installed extension into a native plugin with `agy plugin import gemini`.

### Codex and ChatGPT

Each folder under `skills/` is self-contained (its `SKILL.md`, a copy of the Pipecorn reference, and `agents/openai.yaml`). Add the Pipecorn app from the ChatGPT app directory, or point Codex at the MCP endpoint below, then install the skill folders you need.

### Hermes Agent

```bash
hermes plugins install Pipecorn/pipecorn-skills --no-enable
```

```bash
hermes plugins enable pipecorn
```

```bash
hermes mcp add pipecorn --url https://mcp.pipecorn.com/mcp --auth oauth
```

The package marks the `pipecorn` server `trust: untrusted`, so Hermes asks before each tool call that is not annotated read-only.

### MCP only

Connect the endpoint from any MCP client:

```
https://mcp.pipecorn.com/mcp
```

OAuth clients (Claude, ChatGPT) sign in with a Pipecorn account. Other clients send a personal API key in `X-API-Key` or a workspace key in `X-Workspace-Key`. The server is listed in the official MCP Registry as [`com.pipecorn/mcp`](https://registry.modelcontextprotocol.io/v0/servers/com.pipecorn%2Fmcp/versions/latest). Setup guides: https://docs.pipecorn.com/mcp/overview.

## Skills

### Start

| Skill | What it does |
|---|---|
| `pipecorn-onboarding` | Check your account setup (credits, Sales Navigator, integrations, personas) and run a first play |
| `pipecorn-budget` | Price a campaign against your credits and quotas, and stretch a budget |
| `pipecorn-daily-leads` | Today's 20 people to contact, ranked from your alert signals |

### Find

| Skill | What it does |
|---|---|
| `pipecorn-prospecting` | Build and enrich a lead list from an ICP: preview, extract, enrich |
| `pipecorn-account-list` | Build a target company list from firmographics, funding, growth, traffic, NAF/NAICS codes or SIRENs |
| `pipecorn-tam` | Size a market by segment with free previews, no credits spent |
| `pipecorn-lookalike` | Find people like a best buyer, or companies like your best customers |
| `pipecorn-org` | Map a company's departments and buying committee, and pick who to contact first |
| `pipecorn-sales-navigator` | Extract a Sales Navigator search, run live relationship filters, manage account lists |
| `pipecorn-talent` | Search for people matching a role (search only: no scoring or ranking) |
| `pipecorn-france-smb` | Prospect French companies by NAF code, SIREN, region and size, and find the dirigeant |
| `pipecorn-territories` | Design balanced sales territories with free counts, and build each rep's account list |

### Signals

| Skill | What it does |
|---|---|
| `pipecorn-tech-stack` | Companies using (or not using) given technologies, and stack-adoption alerts |
| `pipecorn-hiring-signals` | Companies hiring for roles that reveal a need, and job-posting alerts |
| `pipecorn-growth-signals` | Recently funded, fast-growing and traffic-rising companies, and signal alerts |
| `pipecorn-new-hires` | Decision makers in their first 90 days in a role |
| `pipecorn-champion-tracking` | Job-change alerts on up to 10,000 known contacts |
| `pipecorn-social-selling` | Turn LinkedIn post engagers into leads, read activity, set social-listening alerts |
| `pipecorn-competitor-conquest` | A competitor's customers, page followers and audience, with a displacement angle |
| `pipecorn-alerts` | What's new across all your alerts, plus create and clean up alerts |

### Research and qualify

| Skill | What it does |
|---|---|
| `pipecorn-account-research` | One-page account brief: firmographics, growth, hiring, stack, news, why now |
| `pipecorn-meeting` | Brief before a call: person, company, recent posts, shared connections, questions |
| `pipecorn-warm-intros` | Who in your LinkedIn network can introduce you to a person or company |
| `pipecorn-inbound` | Identify the person behind an email or phone and score the inbound lead |
| `pipecorn-icp` | Define your ICP and personas from your best customers, validate and save them |
| `pipecorn-qualify` | Qualify or disqualify a lead search's leads against your ICP, with reasons |

### Enrich and clean

| Skill | What it does |
|---|---|
| `pipecorn-csv` | Add verified work emails and mobiles to a contact file |
| `pipecorn-data-hygiene` | Verify email deliverability, report wrong data and get free replacements |

### Engage

| Skill | What it does |
|---|---|
| `pipecorn-outreach` | Personalized cold emails, LinkedIn notes and DMs, call openers |
| `pipecorn-sequence` | Design a multi-touch cadence and add the leads to a connected Lemlist, HeyReach, Instantly or Smartlead campaign |
| `pipecorn-crm` | Push leads to the CRM, outreach tool or dialer connected to Pipecorn |
| `pipecorn-call-list` | Find mobiles for your best leads, write call scripts and load your dialer |
| `pipecorn-winback` | Reopen closed-lost deals and churned customers based on what changed since |
| `pipecorn-abm` | End-to-end account-based play on named accounts |

Invoke a skill by name (for example `/pipecorn:pipecorn-prospecting` in Claude Code) or just describe what you want.

## Example prompts

- "How many Heads of Sales at software companies of 51–200 people are there in France, Germany and the UK? Don't spend anything."
- "Find 50 of them in France and get their emails."
- "Which companies in Benelux use Salesforce but not Gong?"
- "Who commented on this LinkedIn post? Keep the ones that match our ICP."
- "Track job changes of the champions in this CSV."
- "I have a call with the CMO of Alan tomorrow, brief me."
- "Who in my network can introduce me to the decision makers at Mirakl?"
- "Qualify my last lead search and push the qualified leads to HubSpot."
- "Who should I contact today?"
- "Find accounting firms (NAF 69.20Z) in Occitanie with 10 to 50 employees and their managing partner."
- "Which of these closed-lost deals are worth reopening?"
- "What can I do with 5,000 credits this month?"

## Credits and quotas

Pipecorn spends two different things, and every skill keeps them apart:

- **Credits** pay for enrichment and signals: 1 per company or person resolved, 3 per email found, 30 per mobile found, 3 per tech-stack lookup, 1 per email verification, and per lead or company an alert delivers. Values already in your HubSpot or Salesforce are returned free.
- **Plan quotas** cap lead extraction and company import. They reset daily or monthly.

Previews are free. The skills always preview first and state the estimated cost and your balance before spending; nothing paid runs without your explicit approval. See [credits vs limits](https://docs.pipecorn.com/api-reference/credits-vs-limits) and [pricing](https://pipecorn.com/pricing).

## Capability boundary

Pipecorn pushes leads only to the CRMs, outreach tools and dialers already connected to your Pipecorn account (HubSpot, Salesforce, Pipedrive, Attio, Zoho, Lemlist, HeyReach, Instantly, Smartlead, Aircall, Ringover, Allo, CloudTalk, JustCall and more), and only after explicit confirmation of the tool, campaign and lead count. It cannot connect a new tool, create a campaign or its steps, or send a message itself: an outreach campaign you push leads to may start contacting them. Connect tools at https://app.pipecorn.com/settings/integrations.

## Data sources, legal basis and opt-out

- **Where the data comes from**: Pipecorn's database and a waterfall of third-party B2B data providers. Pipecorn does not collect it directly from the people listed.
- **Legal basis and rights**: see the [privacy policy](https://pipecorn.com/privacy-policy).
- **How a listed person opts out**: anyone can object to the processing of their data or ask for its deletion at [contact@pipecorn.com](mailto:contact@pipecorn.com). The skills exclude any contact with an explicit opt-out or do-not-contact signal from outreach and pushes.

## What's in this repo

- `skills/` — the 34 skills, each self-contained
- `shared/pipecorn-reference.md` — tool names, costs, async patterns and business rules; copied into every skill by `scripts/sync-references`
- `evals/` — trigger and non-trigger prompts for each skill
- `plugin.json`, `mcp.json` — portable Agent Plugins 1.0 manifests
- `.claude-plugin/` — Claude Code plugin and self-hosted marketplace
- `.mcp.json` — connects the Pipecorn MCP server in Claude Code
- `gemini-extension.json` — Gemini CLI extension manifest
- `test/` — distribution contract tests (`ruby test/distribution_contract_test.rb`)

## Links

- [Pipecorn](https://pipecorn.com)
- [MCP documentation](https://docs.pipecorn.com/mcp/overview) and [tool reference](https://docs.pipecorn.com/mcp/tools)
- [Agents guide](https://docs.pipecorn.com/agents.md)
- [Pricing](https://pipecorn.com/pricing)
- [Privacy policy](https://pipecorn.com/privacy-policy)
- [Terms of service](https://pipecorn.com/terms-of-service)
- [Support](mailto:contact@pipecorn.com)
