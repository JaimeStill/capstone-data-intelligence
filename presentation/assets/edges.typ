// edges: the layers as the edges of an agent's work. Each layer is its own repositories, standards,
// and records, so an agent's context is one layer. Standards and released versions flow down;
// findings and decisions flow back up as queued edits and new principles.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let W = 330pt * S
#let A = 210pt * S
#diagram(
  spacing: (3.0 * tokens.space-between-shapes, 2.3 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((1, 0), role.std, "\u{F0E3}", "Architecture",
    fn: "principles and standards",
    body: [each repository's STANDARDS.md points to its pages], ref: <arch>, w: W, size: S),
  sys((1, 1), role.engine, "\u{F02D}", "Libraries",
    fn: "one concern each, released by tag",
    body: [go-core · go-messaging · go-ai · docproc · docinfer], ref: <lib>, w: W, size: S),
  sys((1, 2), role.gateway, "\u{F233}", "Services",
    fn: "Mikoshi · Bunrei",
    body: [built on published versions, never a local copy], ref: <svc>, w: W, size: S),
  sys((1, 3), role.client, "\u{F1B3}", "Integration root",
    fn: "contracts · the stack · the dataset",
    body: [contracts first: both services built side by side], ref: <root>, w: W, size: S),

  node((0, 1.5), name: <agent>, block(width: A, stack(dir: ttb, spacing: 6pt * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.cloud, "An agent's context"),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", "one layer at a time"),
      block(spacing: 0pt, line(length: 100%, stroke: tokens.stroke-thin + palette.border)),
      text(size: tokens.size-caption * S, fill: palette.ink, [• one repository \ • its standards, quoted \ • one brief, one slice \ • the released versions \ #h(1em) of the layers below]))),
    shape: "rect", fill: none, stroke: (paint: role.cloud, thickness: tokens.stroke-emphasis, dash: "dashed"),
    inset: tokens.pad-inside-shape * S, corner-radius: tokens.radius-shape),

  flow(<arch>, <lib>, label: "standards", side: left, bend: -25deg, size: S),
  flow(<lib>, <svc>, label: "released tags", side: left, bend: -25deg, size: S),
  flow(<root>, <svc>, label: "contracts", side: left, bend: -25deg, size: S),
  flow(<svc>, <lib>, stroke: e-fb, lfill: role.cloud, label: [findings, \ queued as edits], side: right, bend: -25deg, size: S),
  edge(<svc>, (1.92, 2), (1.92, 0), <arch>, "-|>", stroke: e-fb),
  node((1.92, 1), ilabel([decisions \ become \ principles], fill: role.cloud, size: S),
    fill: palette.surface, stroke: none, inset: 6pt),

  edge(<agent>, <lib>, "-", stroke: e-aux),
  edge(<agent>, <svc>, "-", stroke: e-aux),
)
