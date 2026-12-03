// graduation: spikes answering one question each, and what each answer became, named as the system
// map names them: sqlate, go-messaging, go-ai with docproc and docinfer, the model gateway, and the
// web packages, each sunk to the lowest level at which it is generic.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 255pt * S
#let tag(pos, accent, glyph, title, fn, ref) = node(pos,
  grid(columns: (auto, auto), column-gutter: tokens.gap-cell, align: (left + horizon, left + top),
    text(size: 20pt * S, fill: accent, glyph),
    block(width: W, stack(dir: ttb, spacing: tokens.gap-structured-text * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: accent, title),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", fn)))),
  shape: "rect", fill: palette.surface, stroke: tokens.stroke-default + accent,
  inset: tokens.pad-inside-shape, corner-radius: tokens.radius-shape, name: ref)
#diagram(
  spacing: (3.4 * tokens.space-between-shapes, 0.9 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((0, -0.75), "Spikes · one question each", ref: <sh>, size: S),
  scope-header((1, -0.75), "What the answer became", ref: <gh>, size: S),

  tag((0, 0), role.engine, "\u{F0C3}", "The SQL spike",
    "SQL from authored .sql files?", <s1>),
  tag((0, 1), role.engine, "\u{F0C3}", "The messaging spike",
    "one event contract, any broker?", <s2>),
  tag((0, 2), role.engine, "\u{F0C3}", "Six AI pipeline spikes",
    "a Go model client and processing?", <s3>),
  tag((0, 3), role.engine, "\u{F0C3}", "Five model-hosting spikes",
    "which engine, placement, gateway?", <s4>),
  tag((0, 4), role.engine, "\u{F0C3}", "The web spikes",
    "does a native web stack hold up?", <s5>),

  tag((1, 0), role.std, "\u{F02D}", "sqlate",
    "authored SQL, made composable", <l1>),
  tag((1, 1), role.std, "\u{F02D}", "go-messaging",
    "one contract: outbox, inbox, any broker", <l2>),
  tag((1, 2), role.std, "\u{F02D}", "go-ai · docproc · docinfer",
    "model client, extraction, model stages", <l3>),
  tag((1, 3), role.gateway, "\u{F0E8}", "The model gateway",
    "agentgateway, and the local model hosts", <l4>),
  tag((1, 4), role.client, "\u{F0E3}", "Web packages",
    "a web standard, and four packages", <l5>),

  flow(<s1>, <l1>, label: "proven", side: right, size: S),
  flow(<s2>, <l2>, label: "proven", side: right, size: S),
  flow(<s3>, <l3>, label: "proven", side: right, size: S),
  flow(<s4>, <l4>, label: "proven", side: right, size: S),
  flow(<s5>, <l5>, label: "proven", side: right, size: S),
)
