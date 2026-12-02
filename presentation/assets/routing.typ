// routing: Athena's model traffic through Torii. Athena's server and its ingest become two keyed
// consumers of the one endpoint, chat as interactive and ingest as bulk, beside the capstone's
// services and any capability that comes next; Torii routes each alias to its local host and
// overflows to the cloud.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let C = 205pt * S
#let e-plan = (paint: role.client, thickness: tokens.stroke-emphasis, dash: "dashed")
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#let planned(pos, accent, stroke, glyph, title, fn, ref) = node(pos, name: ref,
  block(width: C, align(left, grid(columns: (auto, auto), column-gutter: tokens.gap-cell,
    text(size: 20pt * S, fill: accent, glyph),
    stack(dir: ttb, spacing: tokens.gap-structured-text * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: accent, title),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", fn))))),
  shape: "rect", fill: palette.surface, stroke: stroke,
  inset: tokens.pad-inside-shape, corner-radius: tokens.radius-shape)

#diagram(
  spacing: (3.4 * tokens.space-between-shapes, 0.7 * tokens.space-between-shapes),
  mark-scale: 130%,

  planned((0, 0), role.client, e-plan, "\u{F086}", "Athena · chat", "interactive key: served first", <ac>),
  planned((0, 1), role.client, e-plan, "\u{F1B3}", "Athena · ingest", "bulk key: served after", <ai>),
  sys((0, 2), role.std, "\u{F1C0}", "Mikoshi · Bunrei",
    fn: "the capstone's consumers", ref: <cap>, w: C, size: S),
  planned((0, 3), role.gateway, e-wait, "\u{F067}", "The next capability", "its own key", <nx>),

  sys((1, 1.5), role.gateway, "\u{F0E8}", "Torii",
    fn: "one keyed endpoint",
    body: [• one address per model alias \
      • a key per consumer \
      • the key's class sets its priority \
      • a log of every request], ref: <gw>, w: 215pt * S, size: S),

  sys((2, 0.75), role.engine, "\u{F2DB}", "Local model hosts",
    fn: "our own hardware, served first",
    body: [GPU layout leaves the application], ref: <loc>, w: 195pt * S, size: S),
  sys((2, 2.25), role.cloud, "\u{F0C2}", "Cloud overflow",
    fn: "agent · vision · audio",
    body: [only when a local host can't answer], ref: <az>, w: 195pt * S, size: S),

  flow(<ac>, <gw>, stroke: e-plan, size: S),
  flow(<ai>, <gw>, stroke: e-plan, size: S),
  flow(<cap>, <gw>, size: S),
  flow(<nx>, <gw>, stroke: e-wait, size: S),
  flow(<gw>, <loc>, label: "route", pos: 0.4, size: S),
  flow(<gw>, <az>, stroke: e-fb, label: "overflow", pos: 0.4, lfill: role.cloud, size: S),
)
