// routing: Athena's model traffic through the model gateway. Athena's server and its ingest become
// two keyed consumers of the one endpoint, chat as interactive and ingest as bulk, beside the
// workbench and the document processor; the gateway routes each model to its local host and
// overflows to the cloud.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let C = 205pt * S
#let e-plan = (paint: role.client, thickness: tokens.stroke-emphasis, dash: "dashed")
#let planned(pos, accent, stroke, glyph, title, fn, ref) = node(pos, name: ref,
  block(width: C, align(left, grid(columns: (auto, auto), column-gutter: tokens.gap-cell,
    text(size: 20pt * S, fill: accent, glyph),
    stack(dir: ttb, spacing: tokens.gap-structured-text * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: accent, title),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", fn))))),
  shape: "rect", fill: palette.surface, stroke: stroke,
  inset: tokens.pad-inside-shape, corner-radius: tokens.radius-shape)

#let across(a, b, y, x0, x1, ..args) = edge((x0, y), (x1, y), "-|>", snap-to: (a, b), ..args)
#diagram(
  spacing: (4.0 * tokens.space-between-shapes, 1.6 * tokens.space-between-shapes),
  mark-scale: 130%,

  planned((0, 0), role.client, e-plan, "\u{F086}", "Athena · chat", "interactive key: served first", <ac>),
  planned((0, 1), role.client, e-plan, "\u{F1B3}", "Athena · ingest", "bulk key: served after", <ai>),
  sys((0, 2), role.std, "\u{F1C0}", "The two services",
    fn: "the workbench · the document processor", ref: <cap>, w: C, size: S),

  sys((1, 1), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "agentgateway · one keyed endpoint",
    body: [• one address per model \
      • a key per consumer \
      • the key's class sets its priority \
      • a log of every request], ref: <gw>, w: 230pt * S, size: S),

  sys((2, 0), role.engine, "\u{F2DB}", "Local model hosts",
    fn: "local hardware, served first",
    body: [GPU layout leaves the application], ref: <loc>, w: 215pt * S, size: S),
  sys((2, 2), role.cloud, "\u{F0C2}", "Cloud overflow",
    fn: "agent · vision · audio",
    body: [only when a local host can't answer], ref: <az>, w: 215pt * S, size: S),

  edge((0, 0), (0.8, 0), (0.8, 1), "-|>", snap-to: (<ac>, <gw>), stroke: e-plan),
  across(<ai>, <gw>, 1, 0, 1, stroke: e-plan),
  edge((0, 2), (0.8, 2), (0.8, 1), "-|>", snap-to: (<cap>, <gw>), stroke: e-req),
  edge((1.25, 1), (1.25, 0), (2, 0), "-|>", snap-to: (<gw>, <loc>), stroke: e-req,
    label: ilabel("route", size: S), label-pos: 0.7, label-side: left, label-fill: palette.surface, label-sep: tokens.label-sep),
  edge((1.25, 1), (1.25, 2), (2, 2), "-|>", snap-to: (<gw>, <az>), stroke: e-fb,
    label: ilabel("overflow", fill: role.cloud, size: S), label-pos: 0.7, label-side: right, label-fill: palette.surface, label-sep: tokens.label-sep),
)
