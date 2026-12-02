// ownership: every fact has one owner. On the left, the capstone today: the workbench and the
// document processor each own their facts in their own database, and only commands, queries, and
// events, through the event stream, cross between them. On the right, the direction one level up:
// the same rule for every domain, each platform owning its facts on one shared event stream, and
// referring to another's facts by ID, never by a copy.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let C = 150pt * S
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#let e-ref = (paint: role.gateway, thickness: tokens.stroke-thin, dash: "dashed")
#let panel(members, ref, stroke) = node(enclose: members, name: ref, [], shape: "rect",
  fill: none, stroke: stroke, inset: tokens.pad-inside-container * S,
  corner-radius: tokens.radius-container, snap: false)
#let domain(pos, ref) = node(pos, name: ref,
  block(width: 0.62 * C, align(left, stack(dir: ttb, spacing: tokens.gap-structured-text * S,
    text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.gateway, [a domain \ platform]),
    text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", "owns its facts")))),
  shape: "rect", fill: palette.surface, stroke: e-wait,
  inset: tokens.pad-inside-shape * S, corner-radius: tokens.radius-shape)

#let owndb(accent) = [#text(fill: accent, "\u{F1C0}") #h(4pt) its own database]
#let anchor(pos, ref, body) = node(pos, name: ref, shape: "rect", fill: none, stroke: none,
  inset: tokens.pad-inside-shape * S,
  box(height: tokens.size-title * S, align(horizon, body)))

#diagram(
  spacing: (1.0 * tokens.space-between-shapes, 1.8 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((1, -2), "In the capstone today", ref: <lh>, size: S),
  sys((0, 0), role.std, "\u{F1C0}", "The workbench",
    fn: "owns contexts, items, chat", body: owndb(role.std), ref: <mik>, w: C, size: S),
  sys((2, 0), role.engine, "\u{F0C5}", "The document processor",
    fn: "owns jobs and their results", body: owndb(role.engine), ref: <bun>, w: 1.2 * C, size: S),
  sys((1, 2), role.cloud, "\u{F0E7}", "Event stream", ref: <st>, size: S),
  node((1, 3), name: <cap>, shape: "rect", fill: none, stroke: none, inset: 0pt,
    text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic",
      "only these three cross a boundary")),
  panel((<lh>, <mik>, <bun>, <st>, <cap>), <left>, tokens.stroke-thin + palette.border),

  flow(<mik>, <bun>, label: "Commands · Queries", size: S),
  edge(<bun>, <st>, "-|>", stroke: e-fb, corner: "|-",
    label: ilabel("Events", fill: role.cloud, size: S), label-side: left, label-pos: 0.3,
    label-fill: palette.surface, label-sep: tokens.label-sep),
  edge(<st>, <mik>, "-|>", stroke: e-fb, corner: "-|"),

  scope-header((6, -2), "Direction", accent: role.gateway, sub: "the same rule for every domain",
    ref: <rh>, size: S),
  domain((5, 0), <d1>),
  domain((6, 0), <d2>),
  domain((7, 0), <d3>),
  anchor((5, 2), <b1>, []),
  anchor((6, 2), <b2>, text(size: tokens.size-title * S, weight: tokens.weight-bold,
    fill: role.cloud, "\u{F0E7}  event stream")),
  anchor((7, 2), <b3>, []),
  node(enclose: (<b1>, <b2>, <b3>), name: <bus>, [], shape: "rect", fill: none,
    stroke: tokens.stroke-default + role.cloud, inset: 0pt, corner-radius: tokens.radius-shape,
    snap: false),
  node((6, 3), name: <rcap>, shape: "rect", fill: none, stroke: none, inset: 0pt,
    text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic",
      "ask · change · announce")),
  panel((<rh>, <d1>, <d2>, <d3>, <bus>, <rcap>), <right>,
    (paint: role.gateway, thickness: tokens.stroke-thin, dash: "dotted")),

  ..for (d, b) in ((<d1>, <b1>), (<d2>, <b2>), (<d3>, <b3>)) {(
    edge(d, b, "<|-|>", stroke: e-fb),
  )},
  flow(<d1>, <d2>, marks: "<|-|>", stroke: e-ref, bend: 70deg, label: "reference by ID, never a copy",
    lfill: role.gateway, size: S),

  edge((3.1, 1), (4.3, 1), "-|>", stroke: e-resp,
    label: ilabel("one level up", size: S), label-side: right,
    label-fill: palette.surface, label-sep: tokens.label-sep),
)
