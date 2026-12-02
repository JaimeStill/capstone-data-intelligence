// harness: the agentic capability, decoupled. The agent loop, graduating out of Mikoshi toward go-ai,
// serves any capability's chat: each brings its own tools, under its own rules, and the loop calls
// models through go-ai and Torii. Beside it, the agent harness work it starts: the answered spike,
// and the planned experiment.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let C = 190pt * S
#let e-plan = (paint: role.client, thickness: tokens.stroke-emphasis, dash: "dashed")
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#let card(pos, accent, stroke, glyph, title, fn, body, ref, w: C) = node(pos, name: ref,
  block(width: w, align(left, grid(columns: (auto, auto), column-gutter: tokens.gap-cell,
    text(size: 20pt * S, fill: accent, glyph),
    stack(dir: ttb, spacing: tokens.gap-structured-text * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: accent, title),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", fn),
      if body != none {
        block(spacing: 0pt, line(length: 100%, stroke: tokens.stroke-thin + palette.border))
      },
      if body != none { text(size: tokens.size-caption * S, fill: palette.ink, body) })))),
  shape: "rect", fill: palette.surface, stroke: stroke,
  inset: tokens.pad-inside-shape, corner-radius: tokens.radius-shape)

#diagram(
  spacing: (1.3 * tokens.space-between-shapes, 1.6 * tokens.space-between-shapes),
  mark-scale: 130%,

  card((0, 0), role.std, tokens.stroke-default + role.std, "\u{F1C0}", "Mikoshi chat",
    "running", [tools: search, read, \ and sub-agents], <mik>),
  card((1, 0), role.client, e-plan, "\u{F233}", "Athena chat",
    "a new surface · proposed", [tools: its own retrieval \ and its document generators], <ath>),
  card((2, 0), role.gateway, e-wait, "\u{F067}", "The next capability",
    "its own tools", none, <nx>),

  card((1, 1), role.gateway, e-wait, "\u{F021}", "Agent loop",
    "graduating: in Mikoshi today, a library next",
    [• tools under allow · ask · deny rules \
      • approvals recorded, then resumed \
      • sessions behind a store interface \
      • sub-agents in the background], <loop>, w: 2 * C),

  sys((1, 2), role.engine, "\u{F0E8}", "go-ai → Torii",
    fn: "one model client, one routing point", ref: <ai>, w: 2 * C, size: S),

  card((3, 1), role.cloud, tokens.stroke-default + role.cloud, "\u{F0C3}", "Agent harness",
    "the work the loop starts",
    [• answered: Go can drive \ #h(1em) an external harness \
      • planned: an experiment \ #h(1em) settles where it lives], <hx>, w: 1.1 * C),

  flow(<mik>, <loop>, stroke: e-aux, size: S),
  flow(<ath>, <loop>, stroke: e-plan, size: S),
  flow(<nx>, <loop>, stroke: e-wait, size: S),
  flow(<loop>, <ai>, stroke: e-aux, size: S),
  flow(<loop>, <hx>, stroke: e-fb, label: "design input", lfill: role.cloud, size: S),
)
