// consumers: Bunrei as a shared ingest service. It never knows its caller, so Mikoshi, Athena, and
// any capability that comes next each submit files through its client module and follow its job
// events, while each keeps its own data and its own rules about who sees it.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let C = 205pt * S
#let e-plan = (paint: role.client, thickness: tokens.stroke-emphasis, dash: "dashed")
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#let consumer(pos, accent, stroke, glyph, title, fn, body, ref) = node(pos, name: ref,
  block(width: C, align(left, grid(columns: (auto, auto), column-gutter: tokens.gap-cell,
    text(size: 20pt * S, fill: accent, glyph),
    stack(dir: ttb, spacing: tokens.gap-structured-text * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: accent, title),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", fn),
      block(spacing: 0pt, line(length: 100%, stroke: tokens.stroke-thin + palette.border)),
      text(size: tokens.size-caption * S, fill: palette.ink, body))))),
  shape: "rect", fill: palette.surface, stroke: stroke,
  inset: tokens.pad-inside-shape, corner-radius: tokens.radius-shape)

#diagram(
  spacing: (1.4 * tokens.space-between-shapes, 3.4 * tokens.space-between-shapes),
  mark-scale: 130%,

  consumer((0, 0), role.std, tokens.stroke-default + role.std, "\u{F1C0}", "Mikoshi",
    "the first consumer · running", [its contexts, search, and chat], <mik>),
  consumer((1, 0), role.client, e-plan, "\u{F233}", "Athena",
    "a second consumer · proposed", [its own data, access rules, \ and search], <ath>),
  consumer((2, 0), role.gateway, e-wait, "\u{F067}", "The next capability",
    "the same client, the same events", [whatever it needs the text for], <nx>),

  sys((1, 1), role.engine, "\u{F0C5}", "Bunrei",
    fn: "bytes in, chunks and vectors out · never knows its caller",
    body: [• takes each file apart, runs the model stages \
      • a client module: everything that crosses its boundary \
      • a profile names the models and the embedding space], ref: <bun>, w: 2.2 * C, size: S),

  flow(<mik>, <bun>, label: "submit", side: right, bend: -12deg, size: S),
  flow(<bun>, <mik>, stroke: e-fb, label: "job events", lfill: role.cloud, side: right, bend: -12deg, size: S),
  ..for (c, st) in ((<ath>, e-plan), (<nx>, e-wait)) {(
    flow(c, <bun>, stroke: st, bend: -12deg, size: S),
    flow(<bun>, c, stroke: e-fb, bend: -12deg, size: S),
  )},
)
