// harness: from agent loop to agent harness, a direction. The workbench's chat, running, and the
// next capability, with its own tools, both use the agent loop, graduating out of the workbench;
// the loop calls models through one client and the model gateway, and it is the design input to an
// agent harness, where the spike has answered that Go can drive an external harness and a planned
// experiment settles where it lives; the factory's own agents run on an external harness today.
#import "design/sv2.typ": *
#show: canvas

#let S = 2.1
#let C = 165pt * S
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#let e-thin = (paint: role.cloud, thickness: tokens.stroke-thin, dash: "dashed")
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
  inset: tokens.pad-inside-shape * S, corner-radius: tokens.radius-shape)

#diagram(
  spacing: (1.2 * tokens.space-between-shapes, 1.4 * tokens.space-between-shapes),
  mark-scale: 130%,

  card((0, 0), role.std, tokens.stroke-default + role.std, "\u{F1C0}", "Workbench chat",
    "running", none, <mik>),
  card((2, 0), role.gateway, e-wait, "\u{F067}", "The next capability",
    "its own tools", none, <nx>, w: 1.3 * C),

  card((1, 1), role.gateway, e-wait, "\u{F021}", "Agent loop",
    "graduating: in the workbench today, a library next",
    [• tools under allow · ask · deny rules \
      • approvals recorded, then resumed \
      • sessions behind a store interface \
      • sub-agents in the background], <loop>, w: 1.85 * C),

  sys((0, 2), role.engine, "\u{F0E8}", "Model client",
    fn: [one model client → \ the gateway], ref: <ai>, w: C, size: S),

  card((2, 2), role.cloud, tokens.stroke-default + role.cloud, "\u{F0C3}", "Agent harness",
    "where the loop leads · a direction",
    [• answered: Go can drive \ #h(1em) an external harness \
      • planned: an experiment \ #h(1em) settles where it lives], <hx>, w: 1.4 * C),

  node((2.6, 1), name: <fx>, shape: "rect", fill: none, stroke: none, inset: 6pt * S,
    stack(dir: ttb, spacing: 5pt * S,
      text(size: tokens.size-label * S, weight: tokens.weight-bold, fill: role.cloud, "the factory's agents"),
      text(size: tokens.size-label * S, fill: palette.ink-subtle, "today: an external harness"))),

  flow(<mik>, <loop>, stroke: e-aux, size: S),
  flow(<nx>, <loop>, stroke: e-wait, size: S),
  flow(<loop>, <ai>, stroke: e-aux, size: S),
  flow(<loop>, <hx>, stroke: e-fb, label: "design input", lfill: role.cloud, size: S),
  flow(<hx>, <fx>, stroke: e-thin, size: S),
)
