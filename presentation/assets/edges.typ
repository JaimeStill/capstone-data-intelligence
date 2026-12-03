// edges: the layers as the edges of an agent's work. Each layer is its own repositories, standards,
// and records, so an agent's context is one layer, drawn here at the services. Standards and
// released versions flow down; findings and decisions flow back up as queued edits and principles.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 330pt * S
#let A = 290pt * S
#diagram(
  spacing: (2.6 * tokens.space-between-shapes, 2.0 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((1, 0), role.std, "\u{F0E3}", "Architecture",
    fn: "principles and standards",
    body: [each repository's STANDARDS.md points to its pages], ref: <arch>, w: W, size: S),
  sys((1, 1), role.engine, "\u{F02D}", "Libraries",
    fn: "one concern each, released by version",
    body: [go-core · go-messaging · go-ai · docproc], ref: <lib>, w: W, size: S),
  sys((1, 2), role.gateway, "\u{F233}", "Services",
    fn: "the workbench · the document processor",
    body: [built on published versions, never a local copy], ref: <svc>, w: W, size: S),

  sys((1, 3), role.cloud, "\u{F0EB}", "An agent's context",
    fn: "one layer at a time",
    body: [one repository · quoted standards · one slice], ref: <agent>, w: W, size: S),

  edge((0.9, 0), (0.9, 1), "-|>", snap-to: (<arch>, <lib>), stroke: e-req,
    label: ilabel("standards", size: S), label-side: left, label-fill: palette.surface, label-sep: tokens.label-sep),
  edge((0.9, 1), (0.9, 2), "-|>", snap-to: (<lib>, <svc>), stroke: e-req,
    label: ilabel("released versions", size: S), label-side: left, label-fill: palette.surface, label-sep: tokens.label-sep),
  edge((1.1, 2), (1.1, 1), "-|>", snap-to: (<svc>, <lib>), stroke: e-fb,
    label: ilabel([findings, \ queued as edits], fill: role.cloud, size: S), label-side: right,
    label-fill: palette.surface, label-sep: tokens.label-sep),
  edge(<svc>, (1.92, 2), (1.92, 0), <arch>, "-|>", stroke: e-fb),
  node((1.92, 1), ilabel([decisions \ become \ principles], fill: role.cloud, size: S),
    fill: palette.surface, stroke: none, inset: 6pt),

  edge((0.9, 3), (0.9, 2), "-|>", snap-to: (<agent>, <svc>), stroke: e-req,
    label: ilabel("scoped to", size: S), label-side: right, label-fill: palette.surface, label-sep: tokens.label-sep),
)
