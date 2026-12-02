# Research: the deck's resources

Gathered 2 December 2026, read-only, for the `presentation` task: the tools, the model deck, the
diagram sources, and what the capstone can show. Recheck any version or status before relying on
it; the `.mikoshi` goal is still shipping.

## Tools

- presenterm 0.16.1 (`/usr/bin`, pacman), the latest upstream release when checked.
- typst 0.15.1, the latest upstream release when checked.
- resvg 0.48.1. presenterm can't decode SVG, so diagrams are rendered to PNG.
- Fletcher 0.5.8 and CeTZ 0.3.4 are in `~/.cache/typst/packages/preview/`. Fletcher 0.6.0 is out,
  but every tau and open-inference-stack source pins `@preview/fletcher:0.5.8`.
- All five open-inference-stack diagrams and one ingredients diagram compiled cleanly under typst
  0.15.1.
- There is no `~/.config/presenterm`: the model deck sets its theme in the slides' front matter.
- None of these tools is in the root's `mise.toml`, so currency doesn't track them yet.

## Diagram sources

- `~/tau/diagrams/ingredients` holds five topics (`text-and-space`, `color-and-glyphs`,
  `shapes-and-variants`, `edges-and-marks`, `labels-and-encapsulation`), each as `.typ` sources
  with light and dark SVG pairs.
- `~/tau/diagrams/design/tokens.typ` and `theme.typ` are a Primer palette in two themes.
- Skills in `~/tau/diagrams/.claude/skills/`: `typst-diagrams`, `diagram-design-system`,
  `diagram-ingredients`, `diagram-authoring`, `tau-diagrams`.

## The model deck: `~/presentations/open-inference-stack`

Last commit 2026-11-17.

- `slides.md`: 373 lines, 12 slides. A 30–40 minute deck runs about two to three times that.
- `assets/*.typ`: five diagrams (`stack`, `hosting`, `mgmt-plane`, `go-ai`, `gateway`), each with
  its `.svg` and `.png`.
- `assets/design/`:
  - `sv2.typ` (88 lines): a `role` accent map; `sys()` system blocks (a glyph, a title, a
    "Function:" line, a body); dashed `scope-header` and `scope` boundaries; the edge styles
    `e-req`, `e-resp`, `e-aux`, `e-fb`, and `e-risk`; `ilabel`; and `flow()`. Its header calls it
    a candidate for `~/tau/diagrams/ingredients`.
  - `tokens.typ`: a lightly edited copy of tau's.
  - `theme.typ`: a one-theme dark kanagawa terminal palette, unlike tau's.
- `demo/env.sh` and `.env.example` set the endpoints, `demo/captured/all-snippets.txt` records a
  run of every snippet, and `demo/media/` holds the vision snippet's image.
- mise tasks:
  - `render`: typst to SVG, then `resvg --width 2560 --background #1f1f28` to PNG;
  - `present`: `presenterm -x slides.md`, where ctrl+e runs a snippet;
  - `export`: self-contained HTML;
  - `export:pdf`: through weasyprint;
  - `clean`.
- The slides use the `terminal-dark` theme with a footer that numbers each slide, plus
  `column_layout`, `![image:width:N%]`, and `bash +exec` live snippets.

## The progress page

https://claude.ai/artifact/Sn4MG7bakjZJu7wYKtUnV1, updated 2 December 2026. Its twelve sections:
the system, client, data contexts, chat agent, hybrid search, ingest, processing, events, chunk
contract, libraries, running it, and status. Each section's figure is hand-written SVG in an SV-2
style, and is the spec for the deck's redraw.

Its status table, as of 2 December:

- both services run in the stack from published images: Bunrei `0.1.1` and Mikoshi `0.1.0`;
- the dataset's 43 items ingest end to end in 896 s;
- 9 libraries were extended;
- Mikoshi is at 27 of 38 tasks;
- 84 PRs have merged across the three repositories;
- only the signal-flow view is still a placeholder in the client.

## What the capstone can show

- The root pins Mikoshi `image/v0.1.0` and Bunrei `0.1.1`. Mikoshi serves on 127.0.0.1:5000 and
  Bunrei on 127.0.0.1:3000.
- Live in Mikoshi `image/v0.1.0`:
  - the context tree, with create, rename, move, and delete;
  - query contexts with a filter editor;
  - resumable upload, which resumes after a reload;
  - the item viewer, and an analysis's origin;
  - streaming chat with tool calls, sub-agents, citations, approvals, and answers saved as
    analyses;
  - hybrid search with facets, in the header.
- Merged in capstone-mikoshi after that image: `bunrei-dev`, `rules-client` (the tool-rules
  dialog), and `relay-race`; `event-relay` was shipping on 2 December.
- Still placeholders: the Signals view (for `signal-flow`) and the item view's versions, stages,
  and lineage (for `standing-analyses`, `signal-flow`, and `lineage`). `chat-usage`,
  `agent-prompt`, `space-switch`, and `admin-overlay` aren't built.
- The demo's live steps (`dataset/dataset.json`):
  - create `share/intelligence/vlf-channel-shift`;
  - rename `share/information-operations` to `information-advantage`;
  - move `share/operations-planning/exercise-quiet-harbor` under `share`;
  - upload `ghost-tape-no-10.ogg` and `opord-26-03-v2.docx`.
- Mikoshi's `web/test/live/demo.test.ts` (`mise run live` in capstone-mikoshi) already scripts the
  walk end to end: the live steps, both uploads (one interrupted and resumed), a streamed chat
  answer saved as an analysis, and opening its origin.
- The recovery scenario needs a second Bunrei replica. Bunrei publishes the fixed port
  `127.0.0.1:${BUNREI_PORT:-3000}`, so a second replica needs a compose change; the roadmap gives
  that change to `acceptance`.

## Agent artifacts

- Mikoshi's agent loop (`capstone-mikoshi/sdk/agent`): tools, allow/deny/ask rules, approval and
  resume, and background sub-agent tasks. It is written to move into go-ai, and its imports are
  held to go-ai and the standard library. go-ai `v0.7.0` itself is the model client plus the
  `infer` CLI.
- `~/experiments/spike-harness-driver` (last commit 2026-11-21) found that Go can drive Pi, Claude
  Code, or OpenCode, through a workflow layer of about 1,800 lines (a DAG, cancellation, SSE, and
  resume after `kill -9`). It has a `clutch` CLI with `examples/` and `scenario/`, and no demo
  task.
- `experiment.harness.spike-go-harness` is planned, and takes Mikoshi's loop as its design input.
- The factory's own artifacts: the roadmap in `~/architecture/standards-lab/roadmap/`, the goal
  records, and marathon 0.26.0. Merged PRs: capstone-data-intelligence 24, capstone-bunrei 23,
  capstone-mikoshi 37.

## Model routing (Torii)

Source: `~/architecture/ai-hosting/docs/gateway.md` and `policy.md`.

- Torii runs agentgateway v1.7.0 and serves one address per alias at `/<alias>/v1`: `agent`,
  `vision`, `audio`, and `embedding`.
- Each consumer has its own key, and the key's class sets its priority and request bucket:
  `interactive` or `bulk`.
- Under full bulk load, an interactive agent request got its first token in 0.5–2.5 s, while bulk
  waited 16.6–21.9 s.
- The agent, vision, and audio aliases overflow to Azure AI Foundry; replies say so in
  `x-gateway-overflow: azure`.
- Each alias goes to an `ai` backend made of priority groups. Today each alias has one host
  ("nothing fails over between hosts"), set by placement policy because there is one workstation
  per row. agentgateway picks a provider within a group through its load balancer (`gateway.md`
  describes its behavior when providers are evicted), so a redundant workstation added as another
  provider in an alias's group would share that alias's load. This is a supported feature waiting
  on hardware, and Torii hasn't exercised it.
