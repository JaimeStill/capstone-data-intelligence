// vision: where Elemental Architecture leads. As libraries interconnect to build services, systems
// interconnect to build an organization: authoritative domains, Identity Management among them,
// each owning its facts, and beyond them sensor-enabled platforms, weapons systems, communications,
// and edge networks, all meeting on one intelligent data platform where only queries, commands,
// and events cross, owned and run for the cost to operate it and the people to run it.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 132pt * S
#let G = 0.55 * tokens.space-between-shapes
#let BH = 34pt * S
#let slot(pos, ref) = node(pos, [], width: W, height: BH, stroke: none, inset: 0pt, name: ref)
#let band(y, accent, title, sub, ref) = (
  slot((0, y), label(str(ref) + "-l")), slot((5, y), label(str(ref) + "-r")),
  node(enclose: (label(str(ref) + "-l"), label(str(ref) + "-r")), name: ref,
    align(center + horizon, stack(dir: ttb, spacing: 6pt * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: accent, title),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", sub))),
    shape: "rect", fill: palette.surface, stroke: tokens.stroke-emphasis + accent,
    inset: 0pt, corner-radius: tokens.radius-shape),
)
#let both = (paint: role.infra, thickness: tokens.stroke-emphasis)
#diagram(
  spacing: (G, 2.4 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((2.5, -0.75), "Systems of record · authoritative domains",
    sub: "each owns its facts", ref: <dh>, size: S),
  sys((0, 0), role.engine, "\u{F233}", "Athena", fn: "knowledge, chat", ref: <d1>, w: W, size: S),
  sys((1, 0), role.engine, "\u{F0D1}", "Logistics", fn: "people, materiel", ref: <d2>, w: W, size: S),
  sys((2, 0), role.std, "\u{F2C1}", "Identity Management", fn: "one Identity for all",
    ref: <d3>, w: 1.3 * W, size: S),
  sys((3, 0), role.engine, "\u{F06E}", "Intelligence", fn: "analysis, reporting", ref: <d4>, w: W, size: S),
  sys((4, 0), role.engine, "\u{F132}", "Security", fn: "access, clearances", ref: <d5>, w: W, size: S),
  sys((5, 0), role.engine, "\u{F0F0}", "Medical", fn: "readiness, care", ref: <d6>, w: W, size: S),
  scope((<dh>, <d1>, <d2>, <d3>, <d4>, <d5>, <d6>), accent: role.engine),

  ..band(1, role.infra, "An intelligent data platform",
    "only queries, commands, and events cross; every record carries the Identity", <bus>),

  sys((0.5, 2), role.cloud, "\u{F072}", "Sensor platforms", fn: "drones, vehicles",
    ref: <x1>, w: 1.25 * W, size: S),
  sys((1.83, 2), role.cloud, "\u{F05B}", "Weapons systems", fn: "targeting, fire control",
    ref: <x2>, w: 1.25 * W, size: S),
  sys((3.17, 2), role.cloud, "\u{F1EB}", "Communications", fn: "voice, data",
    ref: <x3>, w: 1.25 * W, size: S),
  sys((4.5, 2), role.cloud, "\u{F0AC}", "Edge networks", fn: "disconnected at times",
    ref: <x4>, w: 1.25 * W, size: S),
  scope-header((2.5, 2.7), "Beyond systems of record",
    sub: "each through an adapter, its changes arriving as commands", ref: <xh>, size: S),
  scope((<xh>, <x1>, <x2>, <x3>, <x4>), accent: role.cloud),

  ..band(3.7, role.std, "Owned, not licensed",
    "the cost to operate it, and the people to run it", <own>),

  ..range(6).map(x => edge((x, 0), (x, 1), "<|-|>", snap-to: (label("d" + str(x + 1)), <bus>), stroke: both)),
  ..((0.5, 1), (1.83, 2), (3.17, 3), (4.5, 4)).map(((x, k)) =>
    edge((x, 2), (x, 1), "-|>", snap-to: (label("x" + str(k)), <bus>), stroke: e-req)),
)
