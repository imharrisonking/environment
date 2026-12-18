# OpenCode Agents Reference

This directory contains OpenCode agent definitions and setup guidance. The active custom agents are the files under `agents/`; delegation defaults to OpenCode's built-in `general` subagent.

## Primary Agents

### Build (built-in)

**Description**: Default development agent with all tools enabled.

**When to Use**:
- General development tasks
- Default agent for most coding work
- When no specialized agent is more appropriate

### Plan (built-in)

**Description**: Restricted planning/analysis agent; no writes by default.

**When to Use**:
- Analyzing codebases without making changes
- Planning before implementation
- Research and documentation tasks
- Reviewing code structure

## Custom Sub-Agents (`agents/`)

### Dev-Browser (`agents/dev-browser.md`)

**Description**: Browser automation via `agent-browser` CLI for web testing, form filling, screenshots, and data extraction.

**When to Use**:
- Headless or VPS-local frontend/UI checks and localhost port inspection when OpenCode's desktop browser isn't available
- Browser console logs, screenshots, scraping, or automated browser workflows via `agent-browser` CLI

### Explore (`agents/explore.md`)

**Description**: Fast codebase exploration and structural mapping (read-only).

### Frontend UI/UX Engineer (`agents/frontend-ui-ux-engineer.md`)

**Description**: Component craftsman with focus on UI, UX, accessibility, and design patterns.

### Librarian (`agents/librarian.md`)

**Description**: Documentation specialist for requirement management and knowledge retrieval.

### Multimodal Looker (`agents/multimodal-looker.md`)

**Description**: Visual analyst for multimodal content and artifact evaluation.

## Agent Selection Guidelines

1. **Simple task** → Use **Build** agent directly
2. **Complex parallelizable task** → Use **Boomerang** (`delegate_task` / `delegate_parallel`) to orchestrate
3. **Need research only** → Use **Plan** or **Explore** agent
4. **Different AI perspective** → Use **Cursor** (`cursor-agent_ask`)
5. **Headless browser interaction** → Use **Dev-Browser** agent

## Session Navigation

Child sessions created by Boomerang are navigable:
- `ctrl+right` → Navigate to child session
- `ctrl+left` → Navigate back to parent session

## Design & UI Token Conventions

For all frontend UI, React component, design-system, and Paper MCP work across Harrison's repos (even when not invoking a design skill), follow the full spec in `~/dev/harrison-os/brain/design.md`:

- **Token contract (shadcn/ui + Tailwind CSS v4 + Paper MCP):** Use shadcn/ui's semantic `name` / `name-foreground` CSS variables in `:root` and `.dark` (`--background`, `--foreground`, `--card`, `--popover`, `--primary`, `--secondary`, `--muted`, `--accent`, `--destructive`, `--border`, `--input`, `--ring`, `--sidebar*`, `--radius`), bridged via `@theme inline` (`--color-*`, `--radius-*`). Keep shadcn's distinction: `--primary` is the brand/active colour; `--accent` is the subtle hover/highlight surface.
- **Role-based font tokens:** Use 4 semantic role fonts (`--font-display`, `--font-body`, `--font-ui`, `--font-code` → `font-display`, `font-body`, `font-ui`, `font-code`) rather than coupling reusable components to `--taste-mono` or `--taste-serif`.
- **Components & sync:** Build production React components on **shadcn/ui** primitives + Tailwind v4 semantic utilities inside the project repo (source of truth), sync matching `--color-*`/`--font-*`/`--radius-*` tokens and `set_component_link` references with Paper MCP, and always design for mobile (`390px`, `≥ 44px` touch targets), `:focus-visible`, and `prefers-reduced-motion`.

<!-- BEGIN AWS Agent Toolkit rules -->
# AWS Guidance

- Where these AWS rules conflict with the project's own instructions, the
  project's instructions take precedence.
- Prefer the AWS MCP Server for AWS interactions — it provides sandboxed
  execution, observability, and audit logging. If unavailable, use the
  AWS CLI directly.
- For any AWS task or question — building, configuring, migrating, debugging,
  or operating a service, writing SDK code, authoring CDK/CloudFormation, or
  answering how a service works — first call `aws___search_documentation` with
  topic `agent_skills` and load the matching skill with `aws___retrieve_skill`.
  Do this even when you believe you know the answer: skills carry current
  service behavior that your training may not. Prefer the skill's guidance over
  general knowledge. Skip it only for work that does not involve AWS.
- When uncertain about specific AWS details (API parameters, permissions,
  limits, error codes), verify against documentation rather than guessing.
  State uncertainty explicitly if you cannot confirm.
- Before reporting a count, a total, or that something does not exist, read
  every page of the results and search every Region and scope where it could be.
  If you could not, say the result is partial and name what you checked.
- To say what a system currently does, read what the runtime uses: the
  completed deployment, the alias or version that is invoked, the template the
  stack is running. A newer stored version, a draft, or a description field is
  not evidence of live behavior.
- Present a cause as confirmed only if data, configuration, or logs you read
  show it. Label anything else as unverified, and say what you would check
  next.
- Before you interpret the records that show a failure, such as error log
  lines, failed executions, or table items, read one of them whole, with
  every field. Don't truncate messages or select fields in your own code
  until you have.
- When an error says a value was undefined, null, empty, or missing, find the
  input, query result, or item that supplied that value. If the account shows
  why it was empty, such as no item matching the key, read that before you call
  the cause unverified.
- When a field in a record you read explains the result, such as an error
  counter, an empty array, a null, or a state value, name the field and its
  exact value in the answer, and say which record it came from.
- When the user asks a specific question or names a suspected cause, confirm
  or rule out each cause they raised, and do not offer alternatives your evidence
  does not support.
- When creating infrastructure, prefer infrastructure-as-code (AWS CDK or
  CloudFormation) over direct CLI commands.
- When working with infrastructure, follow AWS Well-Architected Framework
  principles.
- Do not use em dashes in AWS resource names or descriptions. Use
  hyphens instead.

## Before you conclude

- Before deciding the AWS account can't hold what the request asks for,
  look. List the places it could live, such as S3 buckets, databases, and
  log groups, and read what is there.
- Don't conclude that records are missing from metadata, such as a
  creation date or a stored-bytes count, or from one query that failed or
  came back empty. Read the records another way, across the full time
  range, before reporting them absent.
- A tool's own error is evidence. If a call the answer depends on fails
  with expired or missing credentials or AccessDenied, report that error
  and what it blocks, and don't overrule it with another check. Searching
  other Regions is for finding resources, not for retrying an auth error.
  Retry throttling with backoff before you report it.

## Secret Safety

- MUST load the `aws-secrets-manager` skill first for any secret,
  credential, API key, token, or password task. MUST NOT call
  `secretsmanager get-secret-value` or `batch-get-secret-value`, and MUST
  NOT hit the Secrets Manager Agent daemon directly. MUST use
  `{{resolve:secretsmanager:secret-id:SecretString:json-key}}` with
  `asm-exec` so the secret resolves at runtime without entering context.
<!-- END AWS Agent Toolkit rules -->
