# pipecorn-skills

Public distribution of the Pipecorn MCP server and its agent skills.

## Editing skills

- One folder per skill under `skills/`, named `pipecorn-<topic>`, with `SKILL.md`, `agents/openai.yaml` and `references/pipecorn-reference.md`.
- Frontmatter keys: only those of the Agent Skills standard (`name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools`). `name` matches the folder.
- The description says what the skill does, when to use it, and which sibling skill to use instead for near misses.
- Reference tools as `pipecorn:<tool>`. Only tools the MCP server exposes; the contract test lists them.
- Facts shared by several skills (costs, async patterns, ID resolution, errors, opt-out) live in `shared/pipecorn-reference.md` only. Edit it there, then run `scripts/sync-references`. Never edit a copy under `skills/*/references/`.
- Every skill that spends credits or quota previews first and asks for explicit approval. Every mutation (push, alert, delete) is confirmed.

## Adding a skill

1. Create the folder and `SKILL.md`.
2. Run `scripts/sync-references`.
3. Add `agents/openai.yaml` and `evals/<skill>.json` (at least 4 trigger and 2 non-trigger cases, each non-trigger naming the skill that should answer).
4. Add the skill to the README tables and to `EXPECTED_SKILLS` in the contract test.
5. Bump the version in every versioned manifest and add a CHANGELOG entry.

## Before pushing

```bash
ruby test/distribution_contract_test.rb
```

Keep the MCP facts in sync with the server (`Pipecorn/mcp-pipecorn`) and its docs (https://docs.pipecorn.com/mcp/tools).
