# OpenCode Configuration

This directory contains OpenCode 2 configuration for the dotfiles repository.

## Structure

### Managed by Git (via this repo)

- `opencode.json` - Main OpenCode configuration (V2 format: model, permissions, MCP servers)
- `cli.json` - Terminal client settings (theme, keybinds); V2-only, not loaded by the background service
- `AGENTS.md` - Agent instructions for this directory
- `rules/` - Rule files (skill-locations, etc.)
- `commands/` - Slash commands (flat, one `.md` per command)
- `skills/` - Agent skills (one directory per skill, containing `SKILL.md`)
- `skills/reference/` - Reference markdown documents (not auto-loaded as skills)
- `agents/` - Custom agent definitions (V2 frontmatter: model, permissions list)
- `plugins/` - Local V2 plugins (auto-discovered from the global config root)
- `themes/` - Custom TUI themes (e.g. gruvbox-material-dark.json)

## Agent Reference

This configuration includes several specialized agents:

- **Build** - Default development agent
- **Plan** - Read-only analysis and planning
- **Explore** - Fast codebase exploration
- **Dev-Browser** - Browser automation using agent-browser CLI
- **Librarian** - Documentation and knowledge retrieval
- **Frontend-UI-UX-Engineer** - UI/UX component craftsman
- **Multimodal-Looker** - Visual artifact analyst
- **General** - Built-in subagent used as the default delegate target

See `AGENTS.md` for complete agent documentation.

## Skill Reference

Custom skills included in this configuration:

- **agent-browser** - Browser automation via CLI
- **context7** - API and library documentation search
- **grep-app** - Real-world code examples from GitHub
- **websearch** - Real-time web search using Exa AI
- **architect** skills (generate-overview, generate-architecture, generate-status, generate-master-plan, generate-spec)
- and more under `skills/`

Reference documents live in `skills/reference/` (they are not advertised as model-invocable skills).

## Custom Tools

TypeScript plugin available for agents (in `plugins/custom-tools.ts`):

- **cursor-agent_ask** - Calls external cursor-agent CLI
- **delegate_task**, **delegate_parallel**, **delegate_children** - Boomerang orchestration

Tools are registered through the V2 plugin API (`@opencode/plugin`, `Plugin.define`, `ctx.tool.transform`). The host provides the `@opencode/plugin` module virtually — no local `node_modules` or `package.json` is needed.

## Slash Commands

Custom slash commands (in `commands/`):

- `/rams` - Accessibility and visual design review
- and more: `/commit`, `/complete-issue`, `/create-issue`, `/new-project`

## Rules

Configuration rules:

- **skill-locations.md** - Guidelines for skill file placement

## Adding Content

### Adding New Tools

1. Add/register the tool in `plugins/custom-tools.ts` via `editor.add(...)`
2. Use JSON Schema for `input` and return `{ content }` from `execute`
3. Keep tool names stable (`filename_export` convention from V1 is preserved by explicit names)

### Adding New Skills

1. Create skill directory in `skills/<skill-id>/`
2. Add `SKILL.md` with proper frontmatter
3. Optionally add `references/` subdirectory with supporting docs

### Adding New Commands

1. Create markdown file in `commands/` directory
2. Add frontmatter with description and agent
3. Follow command execution conventions

## Agent Workflows

### Boomerang Orchestration Pattern

When using the delegate tools:

1. Decompose the task into subtasks
2. Use `delegate_task`/`delegate_parallel` to spawn child sessions
3. Child sessions work in parallel using the built-in `general` or `explore` subagents, or a configured custom subagent
4. Results synthesized when all children complete
5. Navigate with `ctrl+right`/`ctrl+left`

## Development

### Adding Agent Definitions

Agents are defined as markdown files with V2 frontmatter:

```yaml
---
description: Agent description
mode: primary|subagent
model: provider/model#variant
permissions:
  - action: shell
    resource: "*"
    effect: allow
---

# Agent instructions
```

Temperature and other sampling settings belong in model variants (`opencode.json` `providers.*.models.*.variants`) referenced via `model#variant`. Note: GitHub Copilot models (gpt-5.6-luna, gpt-6.1-sol) reject `temperature` outright, so no variants are defined for them — the V1 `temperature:` frontmatter on those agents was a silent no-op and is intentionally dropped.

## Troubleshooting

### Tools not appearing

1. Check `plugins/` layout (a `.ts` file directly inside, or a directory with an entrypoint)
2. Check OpenCode logs for plugin load errors
3. Restart the OpenCode background service

### Skills not loading

1. Check skill directory structure (`SKILL.md` present at any depth, or a root-level `.md`)
2. Verify frontmatter is valid YAML
3. Check for syntax errors in skill file

### Agents not available

1. Verify agent files exist in `agents/` directory
2. Check `AGENTS.md` for documentation
3. Restart OpenCode if new agents added

## References

- [OpenCode V2 Documentation](https://opencode.ai/v2/docs/)
- [V1 to V2 Migration Guide](https://opencode.ai/v2/docs/migrate-v1/)
- [OpenCode V2 Agents](https://opencode.ai/v2/docs/agents/)
- [OpenCode V2 Skills](https://opencode.ai/v2/docs/skills/)
- [OpenCode V2 Plugins](https://opencode.ai/v2/docs/plugins/)
