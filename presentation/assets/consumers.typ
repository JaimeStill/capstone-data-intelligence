// consumers: the document processor as a shared ingest service. It never knows its caller, so the
// workbench, running, and Athena, proposed, each submit a file through its client module and follow
// its job events, while each keeps its own data and its own rules about who sees it.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let C = 225pt * S
#let e-plan = (paint: role.client, thickness: tokens.stroke-emphasis, dash: "dashed")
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

#let lbl(body, fill) = (label: ilabel(body, fill: fill, size: S), label-fill: palette.surface,
  label-sep: tokens.label-sep)
#let pair(top, bottom, x, stroke, verb) = (
  edge((x - 0.1, 0), (x - 0.1, 1), "-|>", snap-to: (top, bottom), stroke: stroke,
    ..if verb != none { lbl(verb, palette.ink-muted) + (label-side: right) }),
  edge((x + 0.1, 1), (x + 0.1, 0), "-|>", snap-to: (bottom, top), stroke: e-fb,
    ..if verb != none { lbl("job events", role.cloud) + (label-side: right) }),
)
#diagram(
  spacing: (2.4 * tokens.space-between-shapes, 2.6 * tokens.space-between-shapes),
  mark-scale: 130%,

  consumer((0, 0), role.std, tokens.stroke-default + role.std, "\u{F1239}", "The workbench",
    "the first consumer · running", [its contexts, search, and chat], <mik>),
  consumer((1, 0), role.client, e-plan, "\u{F233}", "Athena",
    "a second consumer · proposed", [its own data, rules, and search], <ath>),

  sys((0.5, 1), role.engine, "\u{F0C5}", "The document processor",
    fn: "bytes in, chunks and vectors out · never knows its caller",
    body: [• takes each file apart, runs the model stages \
      • a client module: everything that crosses its boundary \
      • a profile names the models it uses], ref: <bun>, w: 2.2 * C, size: S),

  pair(<mik>, <bun>, 0, e-req, "submit"),
  pair(<ath>, <bun>, 1, e-plan, none),
)
