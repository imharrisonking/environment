---
name: design-system
description: Build a repeatable, single-page structured HTML design system (index.html) from an extracted or refined taste folder (e.g. docs/unlisted/<slug>/), covering tokens, typography, core web-app components, mobile layouts/states (390px), and composed landing-page & dashboard example views.
---

# Design System Builder

Turn any extracted or refined taste folder (such as `docs/unlisted/<slug>/` or `taste/<slug>/`) into a **repeatable, single-page structured design system** at `<folder>/design-system/index.html` containing everything needed to build a real web app or landing page — including **mobile (`390px`) layouts and states**.

Every run uses the exact same 8-section blueprint and layout cadence so design systems generated from different source websites are directly comparable and immediately reusable by agents and humans alike.

## Output location

```text
<design-folder>/
├── index.html / v1.html / v2.html …     # Untouched design canvas (never overwritten)
├── components/                           # Optional spun-out React components
└── design-system/
    ├── index.html                        # Complete, self-contained single-page design system
    ├── landing-example.html              # Full-bleed standalone landing page preview (embedded in Section 08)
    └── dashboard-example.html            # Full-bleed standalone web-app/dashboard preview (embedded in Section 08)
```

Putting the design system in `<design-folder>/design-system/index.html` keeps the design canvas untouched and makes it immediately viewable at `<server-url>/<slug>/design-system/` (e.g. `http://localhost:4848/<slug>/design-system/` and `https://photon.bitterling-ph.ts.net:4848/<slug>/design-system/`). Always label back-links to the canvas as **Design canvas** (never "Taste canvas").

## 1. Gather inputs (including mobile check)

1. Read the source taste folder:
   - Latest `vN.html` if refined (plus `decisions.md`), otherwise `index.html`.
   - Extract all `:root` variables, `<link>` font sheets, header `Feels` / `Rules` / `Swaps` / `Avoid`, and every piece's measured CSS.
   - Check `<design-folder>/components/` for any spun-out components so they are featured inside Section 05 (Signature Components).
2. **Check mobile behavior (390px):**
   - Inspect whether mobile measurements or screenshots (`phone-1.png`, responsive CSS, mobile toolbar/drawer patterns) were captured for the source.
   - If the source URL is reachable and mobile behavior was not yet measured, check the source at `390×844` (or note explicitly what responsive adaptations were derived from the taste rules).
   - Define concrete mobile tokens and rules: base prose size/line-height on mobile, minimum `44×44px` touch targets for interactive controls, padding (`16px`–`20px`), collapsed navigation (drawer/sheet or compact top bar), and stacked card/table grids.

## 2. Repeatable 8-section single-page blueprint

Build `<design-folder>/design-system/index.html` as one clean, self-contained, scrollable HTML page styled **in the target taste's own design language** (using its `:root` values, fonts, grounds, hairlines, and radii). Build the sticky top section jump bar (`01`–`08`) using **the settled top-navigation pattern from the latest taste revision** (e.g. an expanding/collapsing scroll-progress pill if the taste uses one), plus a clean `@media print` / narrow-screen responsive layout.

Always follow Harrison's canonical token contract in `~/dev/harrison-os/brain/design.md` (shadcn/ui `:root` / `.dark` semantic pairs + Tailwind CSS v4 `@theme inline` + 4 semantic role fonts `--font-display`, `--font-body`, `--font-ui`, `--font-code` + 1-for-1 Paper MCP `--color-*` / `--font-*` / `--radius-*` naming).

Always include these **exact 8 numbered sections in this exact order**:

### `01 · Identity & Tokens`
- Design system title (original name derived from the taste, never the source brand's trademark), source folder + version, `Feels` one-liner, numbered `Rules`, `Swaps`, and `Avoid`.
- Copy-ready **shadcn/ui + Tailwind CSS v4 `globals.css`** block (`:root` + `.dark` in OKLCH + `@theme inline` mapping `--color-background`…`--color-sidebar*`, `--radius-*`, and `--font-display` / `--font-body` / `--font-ui` / `--font-code`) with a working one-click **Copy** button, so it drops straight into any shadcn/ui repo and round-trips cleanly with Paper MCP (`create_tokens` / `get_tokens({ format: "tailwind" })`).

### `02 · Color System`
- Proportional colour strip + structured swatch grid grouped by **shadcn/ui semantic roles**:
  - **Surfaces & Grounds:** `--background` / `--foreground`, `--card` / `--card-foreground`, `--popover` / `--popover-foreground`, `--sidebar` / `--sidebar-foreground`
  - **Actions & States:** `--primary` / `--primary-foreground` (main brand/active colour), `--secondary` / `--secondary-foreground`, `--muted` / `--muted-foreground`, `--accent` / `--accent-foreground` (subtle hover/highlight wash), `--destructive` / `--destructive-foreground`
  - **Chrome & Data:** `--border`, `--input`, `--ring`, `--chart-1`…`--chart-5` (plus any taste-specific extras like `--highlight`)
- Each swatch displays exact hex + OKLCH, shadcn variable name, role, and clickable copy-value behavior. Include dark-mode tokens (`.dark`) where relevant.

### `03 · Typography & Scale`
- Font family specimen cards mapped to the **4 semantic font roles** (`--font-display`, `--font-body`, `--font-ui`, `--font-code`), showing large `Aa` / `01`, character set, weights in use, and swap notes.
- Complete typographic ladder at real rendered sizes (`Display / H1`, `H2`, `H3`, `Body`, `Deck / Lead`, `Caption / Meta`, `UI Chrome`, `Inline Code`, `Tabular Numerals`) with exact `weight · size/line-height · tracking` labels.

### `04 · Layout, Spacing, Radii & Depth`
- Visual spacing scale bars (`4px`, `8px`, `12px`, `16px`, `24px`, `32px`, `48px`, `64px`, etc.).
- Border-radius tiles (`none` / `2px` / `4px` / `6px` / whatever the taste uses), hairline/divider styles, and shadow/bevel specimens.
- Container width & grid rhythm diagram (showing desktop proportions + mobile `390px` single-column reflow).

### `05 · Web App Component Library`
Interactive, live-coded specimens styled strictly from `:root` tokens, showing real `:hover`, `:active`, `:focus-visible`, selected, and disabled states:
1. **Buttons & Actions:** primary, secondary/ghost, subtle/icon, destructive, plus any signature button style (e.g. beveled CTA) across rest/hover/press/focus/disabled.
2. **Form Controls:** text input (default, focus, error, disabled), search input, select dropdown, textarea, checkbox, radio, toggle switch, and slider/segmented control.
3. **Navigation:** top app bar / toolbar, sidebar nav list (active + hover states), tabs, breadcrumbs, and pagination.
4. **Data Display & Editorial:** content card, stat/KPI card, data table (header, rows, tabular numbers), badges/tags/status pills, callout/alert banner, inline code & pre/ASCII block.
5. **Overlays & Feedback:** modal/dialog preview, tooltip/popover, toast notification, empty state, and loading skeleton.
6. **Signature Components:** live interactive showcases of the source's distinctive elements and any spun-out components from `<design-folder>/components/`.

### `06 · Motion & Micro-interactions`
- Calm looping (with `Pause` button) + click-to-trigger specimens of the taste's real transitions, hover timing, and state changes, with `@media (prefers-reduced-motion: reduce)` support.

### `07 · Mobile System (`390px` Viewport)`
Dedicated mobile section with **actual `390px`-wide framed device previews** side by side (never just text notes):
- **Mobile Navigation & Toolbar:** compact header, menu drawer / sheet open state, touch-sized controls (`≥ 44px` hit area).
- **Mobile Controls & Forms:** full-width stacked inputs, buttons, segmented toggles, and touch states.
- **Mobile Cards & Data:** responsive reflow of tables (horizontal scroll or stacked key-value cards) and stacked metric/content cards.
- Concise summary strip of mobile breakpoint rules (`< 640px` / `< 768px` / `< 1024px`).

### `08 · Composed Example Views (Multi-Width + Fullscreen + Standalone)`
Build two complete, full-bleed standalone HTML pages inside `design-system/` (`landing-example.html` and `dashboard-example.html`) using **100% original invented product copy and SVG diagrams** (never the source's logos, photos, or text), and embed them live in Section 08 via `<iframe>` so genuine CSS responsive breakpoints fire at every viewport width:
- **Preview controls on every example:** width toggles (**`Full`**, **`1280px`**, **`768px`**, **`390px`**), an in-page **`Fullscreen ⤢`** edge-to-edge modal preview (with its own floating width switcher + `Esc` close, styled in **the target taste's own toolbar chrome** so its buttons match the surface contrast — e.g. frosted light chrome on light-only systems, dark chrome only when the system defines dark-surface buttons), and an **`Open page ↗`** link to view the standalone file directly in a new tab (each standalone page hides its floating `← Back to Design System` pill when embedded in an iframe).
1. **Example A · Landing Page (`landing-example.html`):** top nav (using the taste's settled navigation pattern), hero (headline, subtitle, primary/secondary CTA, signature drawn illustration/visual), editorial stat/feature sections, pricing/CTA band, and minimal footer.
2. **Example B · Web App / Dashboard (`dashboard-example.html`):** sidebar + sticky top bar, filter/action row, 3–4 KPI cards, structured interactive data table or activity list, and a contextual detail/settings inspector panel.

## 3. Quality rules & verification

- **Zero placeholders or source copying:** No lorem ipsum, no grey boxes standing in for graphics, and never copy the source's logos, brand names, photos, or copy.
- **Strict fidelity to the taste:** Honor every `Rule` and `Avoid` from the source canvas. Do not inject generic SaaS gradients, oversized rounded pills, or off-palette shadows that contradict the taste.
- **Accessibility:** Every interactive element has `:focus-visible`, proper labels, readable contrast, and `prefers-reduced-motion` handling.
- **Self-check:** Run headless browser verification on `<design-folder>/design-system/index.html` (and verify `landing-example.html` / `dashboard-example.html` load cleanly) at both desktop (`1440×900`) and mobile (`390×844`) viewports via `measure.mjs shot` (uses Blood Browser by default; pass `--browser chrome` if a Chrome-only API is needed), check for zero console errors, visually inspect the captures, and fix any clipping, font fallback, or horizontal overflow before reporting. If you use `agent-browser`, always run `agent-browser close` when finished so no idle browser daemon stays resident.

## 4. Report & serve

- If a local server (e.g. `session.mjs` on port `4848` or `docs` on port `4000`) is serving the parent folder, share **both** the `http://localhost:<port>/<slug>/design-system/` URL (for Rex / SSH port-forwarding) and the Tailscale URL (`https://photon.bitterling-ph.ts.net:<port>/<slug>/design-system/`), plus direct links to `landing-example.html` and `dashboard-example.html`.
- Summarize the file path, sections included, mobile adaptations, any spun-out components incorporated, and how to refine or build from it next.
