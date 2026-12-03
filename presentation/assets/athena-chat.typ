// athena-chat: Athena's chat on the agent loop. The workbench's chat runs on the loop today, and a
// proposed Athena chat brings its own capabilities as tools. The loop is built into the workbench
// and slated to promote into go-ai, so what the layer evolves over time reaches both, and it calls
// every model through go-ai and the model gateway.
#import "design/sv2.typ": *
#show: canvas

#let S = 2.1
#let C = 165pt * S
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
  inset: tokens.pad-inside-shape * S, corner-radius: tokens.radius-shape)

#let across(a, b, y, x0, x1, ..args) = edge((x0, y), (x1, y), "-|>", snap-to: (a, b), ..args)
#diagram(
  spacing: (3.2 * tokens.space-between-shapes, 1.5 * tokens.space-between-shapes),
  mark-scale: 130%,

  card((0, 0), role.std, tokens.stroke-default + role.std, "\u{F1239}", "Workbench chat",
    "running", [tools: search, read, \ and sub-agents], <mik>),
  card((0, 1), role.client, e-plan, "\u{F233}", "Athena chat",
    "a new surface · proposed", [tools: its own \ capabilities], <ath>),

  card((1, 0.5), role.gateway, e-wait, "\u{F021}", "Agent loop",
    "in the workbench · slated for go-ai",
    [• tools under allow · ask · deny rules \
      • approvals recorded, then resumed \
      • sessions behind a store interface \
      • sub-agents in the background], <loop>, w: 1.5 * C),

  card((1, 1.85), role.gateway, e-wait, "\u{F067}", "Over time",
    "what the layer evolves reaches each chat",
    [skills · commands · MCP], <grow>, w: 1.5 * C),

  sys((2, 0.5), role.std, "\u{F121}", "go-ai",
    fn: [to the model gateway], ref: <ai>, w: 0.75 * C, size: S),

  across(<mik>, <loop>, 0.2, 0, 1, stroke: e-aux),
  across(<ath>, <loop>, 0.8, 0, 1, stroke: e-plan),
  edge(<grow>, <loop>, "-|>", stroke: e-wait),
  across(<loop>, <ai>, 0.5, 1, 2, stroke: e-aux),
)
