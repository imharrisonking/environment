---
name: extract-component
description: Spin out a specific UI component from a design canvas (e.g. under docs/unlisted/<slug>/ or taste/<slug>/) into a reusable React + TypeScript + Tailwind CSS v4 component with a standalone preview and spec, and register it by simple name for reuse across other designs.
---

# Extract Component

Promote a single standout component from an extracted or refined design canvas into a clean, reusable **React + TypeScript + Tailwind CSS v4** component inside that design's folder, so Harrison can later reference it by a simple descriptive name when building or refining any other site or app.

## When to use

Use **on demand** when Harrison asks to spin out, extract, or save a specific component from a design canvas (e.g. *"spin out the vernier scrollbar from making-software"*, *"extract the top toolbar as a React component"*). Never auto-extract every card from a canvas.

## Output layout

Keep each spun-out component inside its source design folder so provenance and tokens stay clear, and register it in a lightweight cross-design index when working under `docs/unlisted/`:

```text
<design-folder>/
├── index.html / v1.html / v2.html …
└── components/
    └── <component-slug>/
        ├── <ComponentName>.tsx   # Reusable React + TypeScript + Tailwind CSS v4 component
        ├── preview.html          # Standalone interactive preview (zero build step)
        └── README.md             # Source design/version, props, CSS tokens, and usage notes
```

When `<design-folder>` is under `docs/unlisted/`, also add or update a row in `docs/unlisted/components.md` mapping `<component-slug>` → source design, version, summary, and path.

## Workflow

### 1. Read the source taste & version
- Identify `<design-folder>` (e.g. `docs/unlisted/<slug>/` or `taste/<slug>/`) and target version:
  - If Harrison names a version (e.g. `v2`), read `<design-folder>/v2.html`.
  - Otherwise, if `v1.html` / `vN.html` files exist, read the latest `vN.html` (and `decisions.md` if present).
  - Otherwise read `<design-folder>/index.html`.
- Extract:
  - The `:root` design tokens from `<head>`.
  - Relevant rules & `Avoid` constraints from the header comment.
  - The target component's `<template>` markup, CSS, states (`:hover`, `:active`, `:focus-visible`, `disabled`), motion timings, and setup script.

### 2. Design the React component (`<ComponentName>.tsx`)
- Follow Harrison's canonical token & component contract in `~/dev/harrison-os/brain/design.md`.
- Target stack: **React 19 + TypeScript + Tailwind CSS v4 + shadcn/ui conventions** (zero external runtime dependencies unless Harrison explicitly asks, or composing cleanly with shadcn/ui primitives when living inside a project repo).
- **Use the shadcn/ui + Tailwind v4 + Paper-aligned semantic token contract:**
  - Preserve the component's exact geometry, spacing, states, keyboard behavior, and motion timings.
  - Consume **shadcn/ui CSS custom properties** (`--background`, `--foreground`, `--card`, `--card-foreground`, `--popover`, `--primary`, `--primary-foreground`, `--secondary`, `--muted`, `--muted-foreground`, `--accent`, `--accent-foreground`, `--border`, `--input`, `--ring`, `--radius`) and **4 semantic role fonts** (`--font-display`, `--font-body`, `--font-ui`, `--font-code`) — NEVER couple reusable components exclusively to `--taste-mono` or `--taste-serif`.
  - Remember shadcn's semantic split: **`--primary`** is the main brand/active colour; **`--accent`** is the subtle hover/highlight wash.
  - Chain fallbacks from shadcn/ui role tokens → optional legacy `--taste-*` → the source design's exact defaults (e.g. `var(--primary, var(--taste-accent, #103dff))`, `var(--font-ui, var(--taste-mono, "Departure Mono", ui-monospace, monospace))`), plus `className`, `style`, and semantic props so the component looks identical standalone *and* re-themes automatically inside any shadcn/ui light/dark app or Paper-linked codebase.
- Design clean, composable props (`children`, named slots, explicit enums/booleans, sensible defaults) so the component can later be linked 1-for-1 in Paper MCP via `set_component_link`.
- Include full TypeScript prop types with sensible defaults and brief JSDoc comments.
- Enforce accessibility and polish:
  - Semantic HTML (`<button type="button">`, `<nav>`, `<aside>`, `aria-label`, `aria-pressed`, `aria-expanded`, `data-slot`).
  - Visible `:focus-visible` outlines using `--ring` / `--primary`.
  - Respect `prefers-reduced-motion: reduce` for every transition and animation.
  - Handle responsive/mobile (`390px`) behavior cleanly (`≥ 44×44px` touch targets, explicit mobile fallback drawer/sheet when needed).
- Original content/copy only — never embed the source website's trademarks, logos, or copyrighted copy.

### 3. Build a standalone live preview (`preview.html`)
- Self-contained HTML file (no build step) loading the component's open-license fonts in `<head>` and demonstrating:
  - Every interactive state (rest, hover, active/toggled, focus, disabled) working live.
  - A realistic minimal context (e.g. scrollable container for a scrollbar, sticky paper header for a toolbar) so the interaction can be felt directly.
  - A compact viewport toggle (`Desktop` / `Mobile 390px`) when mobile behavior differs.
- Verify `preview.html` renders with zero console errors (using `node ~/.config/opencode/skills/extract-taste/measure.mjs shot <preview.html> <tmp.png>` when Chrome is available; run captures sequentially or use `--also 390x844:<mobile.png>` — `measure.mjs` automatically serializes Chrome on `<= 4 GiB` hosts, and always `agent-browser close` if using `agent-browser`) and inspect the screenshot.

### 4. Write `README.md` and update the component index
- Write a concise `README.md` inside `<design-folder>/components/<component-slug>/` covering:
  - Component name, simple lookup slug, source design + version (e.g. `making-software · index.html`), and date.
  - What makes it work (2–3 concrete design mechanics).
  - Props summary, CSS custom property hooks (with defaults), and minimal JSX usage example.
- If under `docs/unlisted/`, update `docs/unlisted/components.md` so future sessions can look up any component by its simple descriptive name (e.g. `vernier-scrollbar`, `reading-toolbar`).

### 5. Report concisely
- Share the created file paths, live preview URL (if a local/Tailscale server is already serving the parent folder), the simple name Harrison can use to reference it later, and any notable props or mobile behavior.
