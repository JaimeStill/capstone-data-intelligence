// graduation: spikes answering one question each, and what each answer became: a library, a
// gateway, or a standard, sunk to the lowest level at which it is generic.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 255pt * S
#diagram(
  spacing: (4.2 * tokens.space-between-shapes, 0.9 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((0, -0.75), "Spikes · one question each", ref: <sh>, size: S),
  scope-header((1, -0.75), "What the answer became", ref: <gh>, size: S),

  sys((0, 0), role.engine, "\u{F0C3}", "The SQL spike",
    fn: "SQL from authored .sql files?", ref: <s1>, w: W, size: S),
  sys((0, 1), role.engine, "\u{F0C3}", "The messaging spike",
    fn: "one event contract, any broker?", ref: <s2>, w: W, size: S),
  sys((0, 2), role.engine, "\u{F0C3}", "Six AI pipeline spikes",
    fn: "a Go model client and processing?", ref: <s3>, w: W, size: S),
  sys((0, 3), role.engine, "\u{F0C3}", "Five model-hosting spikes",
    fn: "which engine, placement, gateway?", ref: <s4>, w: W, size: S),
  sys((0, 4), role.engine, "\u{F0C3}", "The web spikes",
    fn: "does a native web stack hold up?", ref: <s5>, w: W, size: S),

  sys((1, 0), role.std, "\u{F02D}", "The SQL library",
    fn: "a library", ref: <l1>, w: W, size: S),
  sys((1, 1), role.std, "\u{F02D}", "The messaging libraries",
    fn: "libraries: events, outbox, queues", ref: <l2>, w: W, size: S),
  sys((1, 2), role.std, "\u{F02D}", "The model libraries",
    fn: "model client, extraction, model stages", ref: <l3>, w: W, size: S),
  sys((1, 3), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "and the local model hosts", ref: <l4>, w: W, size: S),
  sys((1, 4), role.client, "\u{F0E3}", "A web standard and its packages",
    fn: "a standard, and libraries", ref: <l5>, w: W, size: S),

  flow(<s1>, <l1>, label: "proven", side: right, size: S),
  flow(<s2>, <l2>, label: "proven", side: right, size: S),
  flow(<s3>, <l3>, label: "proven", side: right, size: S),
  flow(<s4>, <l4>, label: "proven", side: right, size: S),
  flow(<s5>, <l5>, label: "proven", side: right, size: S),
)
