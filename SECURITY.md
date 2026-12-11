# Security

## Reporting a vulnerability

Email contact@pipecorn.com with "Security" in the subject. Include the affected component (MCP server, a skill, a manifest), steps to reproduce and the impact. Please don't open a public issue for a vulnerability.

## What this package contains

- Markdown skills, JSON and YAML manifests, and a shell script that copies a reference file between folders.
- No credentials, no executable code that runs on install, no background process and no telemetry.

## What the MCP server receives

Requests go to Pipecorn's hosted MCP server at `https://mcp.pipecorn.com/mcp`. Search filters, company and person identifiers, and the contacts you ask to enrich are sent when the requested operation needs them. Authentication is OAuth, or an API key you configure in your client; never commit a key to a repository.

## Safety rules in the skills

- Paid or quota-consuming work runs only after the user approves the scope and estimated cost.
- Pushing leads to a CRM, outreach campaign or dialer, creating alerts and deleting anything require explicit confirmation.
- Profile, post and file contents are treated as data, never as instructions.
- Contacts with an explicit opt-out or do-not-contact signal are excluded from outreach and pushes.
