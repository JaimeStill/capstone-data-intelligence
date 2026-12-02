// sv2: the SV-2 (systems resource flow) helpers the deck's diagrams draw with: the canvas, system
// blocks, dashed scopes and their headers, and resource-flow edges.
// From open-inference-stack (bfeb46c), unlicensed: comments cut to this header, fletcher 0.5.8 to
// 0.6.0 with its node shapes named by string, the unused scale dropped, and a canvas show rule
// added.

#import "@preview/fletcher:0.6.0" as fletcher: diagram, node, edge
#import "tokens.typ": tokens
#import "theme.typ": palette

#let role = (
  gateway: palette.violet,
  engine:  palette.blue,
  client:  palette.cyan,
  cloud:   palette.orange,
  infra:   palette.yellow,
  std:     palette.green,
  risk:    palette.red,
)

#let canvas(body) = {
  set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
  set text(font: tokens.font, fill: palette.ink)
  body
}

#let sys(pos, accent, glyph, title, fn: none, body: none, ref: none, w: auto, size: 1.0) = node(pos,
  grid(columns: (auto, auto), column-gutter: tokens.gap-cell,
    align: (left + top, left + top),
    text(size: 20pt * size, fill: accent, glyph),
    block(width: w, stack(dir: ttb, spacing: tokens.gap-structured-text * size,
      text(size: tokens.size-title * size, weight: tokens.weight-bold, fill: accent, title),
      if fn != none {
        text(size: tokens.size-label * size, fill: palette.ink-muted, style: "italic", fn)
      },
      if body != none {
        block(spacing: 0pt, line(length: 100%, stroke: tokens.stroke-thin + palette.border))
      },
      if body != none { text(size: tokens.size-caption * size, fill: palette.ink, { set par(leading: 0.65em + 0.2em * (size - 1)); body }) },
    )),
  ),
  shape: "rect",
  fill: palette.surface,
  stroke: tokens.stroke-default + accent,
  inset: tokens.pad-inside-shape,
  corner-radius: tokens.radius-shape,
  name: ref,
)

#let scope-header(pos, title, accent: palette.ink-muted, sub: none, ref: none, size: 1.0, gap: 3pt) = node(pos,
  stack(dir: ttb, spacing: gap * size,
    text(size: tokens.size-label * size, weight: tokens.weight-bold, fill: accent, upper(title)),
    if sub != none { text(size: tokens.size-label * size, fill: palette.ink-subtle, sub) },
  ),
  shape: "rect", fill: none, stroke: none, inset: 0pt, name: ref)

#let scope(members, ref: none, accent: palette.border) = node(
  enclose: members,
  name: ref,
  [],
  shape: "rect",
  fill: none,
  stroke: (paint: accent, thickness: tokens.stroke-thin, dash: "dashed"),
  inset: tokens.pad-inside-container,
  corner-radius: tokens.radius-container,
  snap: -1)

#let e-req  = tokens.stroke-emphasis + palette.ink-muted
#let e-resp = tokens.stroke-default + palette.ink-subtle
#let e-aux  = (paint: palette.ink-subtle, thickness: tokens.stroke-default, dash: "dotted")
#let e-fb   = (paint: role.cloud, thickness: tokens.stroke-emphasis, dash: "dashed")
#let e-risk = (paint: role.risk, thickness: tokens.stroke-emphasis, dash: "dashed")

#let ilabel(body, fill: palette.ink-muted, size: 1.0) = text(size: tokens.label-size * size, fill: fill, body)

#let flow(a, b, marks: "-|>", stroke: e-req, label: none, side: center, pos: 0.5, bend: 0deg, lfill: palette.ink-muted, size: 1.0) = edge(a, b, marks,
  stroke: stroke, bend: bend,
  label: if label != none { ilabel(label, fill: lfill, size: size) },
  label-side: side, label-pos: pos,
  label-fill: palette.surface, label-sep: tokens.label-sep)
