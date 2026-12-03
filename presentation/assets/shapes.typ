// shapes: Athena today and Athena on shared layers. Today document processing and model access are
// built inside Athena, for Athena alone: not reusable and not a standard. Carved out, they become
// two adjacent shared layers, the document processor calling the model gateway, and Athena keeps its
// own service boundary, largely as it is; any other service builds on the same two layers.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 255pt * S
#let G = 2.0 * tokens.space-between-shapes
#diagram(
  spacing: (G, 1.3 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((0, 0), "Today · inside Athena", sub: "built for one service", ref: <mh>, size: S),
  sys((0, 1), role.client, "\u{F233}", "Athena",
    fn: "chat · search · its own capabilities", ref: <a1>, w: W, size: S),
  sys((0, 2), palette.ink-muted, "\u{F15C}", "Document processing",
    fn: "built in",
    body: [no other service can reuse it], ref: <d1>, w: W, size: S),
  sys((0, 3), palette.ink-muted, "\u{F2DB}", "Model access",
    fn: "built in",
    body: [a standard for Athena alone], ref: <m1>, w: W, size: S),
  scope((<mh>, <a1>, <d1>, <m1>), accent: role.client),

  node((1, 2), stack(dir: ttb, spacing: 8pt * S,
      text(size: 2 * tokens.size-title * S, fill: role.cloud, "\u{F061}"),
      ilabel([carve out, \ layer by layer], fill: role.cloud, size: S)),
    fill: none, stroke: none),

  scope-header((2.5, 0), "Elemental · Athena on shared layers", sub: "reusable, released by version: a standard every service shares", ref: <eh>, accent: role.std, size: S),
  sys((2.5, 1), role.client, "\u{F233}", "Athena",
    fn: "its own service boundary",
    body: [largely as it is today], ref: <a2>, w: W, size: S),
  sys((2, 2), role.engine, "\u{F15C}", "The document processor",
    fn: "carved out once",
    body: [a service any consumer calls], ref: <d2>, w: W, size: S),
  sys((3, 2), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "with go-ai, carved out once",
    body: [one door for every model], ref: <g2>, w: W, size: S),
  sys((2.5, 3), role.client, "\u{F233}", "Any other service",
    fn: "the workbench, and the next",
    body: [builds on the same layers], ref: <o2>, w: W, size: S),
  scope((<eh>, <a2>, <o2>, <d2>, <g2>), accent: role.std),

  edge(<a1>, <d1>, "-|>", stroke: e-aux),
  edge(<d1>, <m1>, "-|>", stroke: e-aux),
  edge((2.25, 1), (2.25, 2), "-|>", snap-to: (<a2>, <d2>), stroke: e-req),
  edge((2.75, 1), (2.75, 2), "-|>", snap-to: (<a2>, <g2>), stroke: e-req),
  edge((2.25, 3), (2.25, 2), "-|>", snap-to: (<o2>, <d2>), stroke: e-req),
  edge((2.75, 3), (2.75, 2), "-|>", snap-to: (<o2>, <g2>), stroke: e-req),
  edge(<d2>, <g2>, "-|>", stroke: e-req),
)
