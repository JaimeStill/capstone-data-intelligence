// vision: where Elemental Architecture leads. Systems interconnect to build an organization as
// libraries interconnect to build services: Identity Management at the centre of a web of
// authoritative domains, feeding each the one Identity; Athena beneath them as the organization's
// contextual memory, ingesting what they record; and around them a global web of tactical mission
// systems at the edge, in DDIL conditions, connecting back to the core when they can.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 118pt * S
#let feed = tokens.stroke-emphasis + role.std
#let mesh = (paint: palette.ink-subtle, thickness: tokens.stroke-default, dash: "dotted")
#let edge-web = (paint: role.cloud, thickness: tokens.stroke-emphasis, dash: "dashed")
#let ingest = tokens.stroke-emphasis + role.client
#let slot(pos, ref) = node(pos, [], width: W, height: 34pt * S, stroke: none, inset: 0pt, name: ref)
#diagram(
  spacing: (1.5 * tokens.space-between-shapes, 1.5 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((0, -3.3), "Tactical edge · DDIL", accent: role.cloud,
    sub: "a global web of mission systems: denied, disrupted, intermittent, limited", size: S),
  sys((-4, -1), role.cloud, "\u{F072}", "Sensor platforms", fn: "drones, vehicles", ref: <t1>, w: 1.2 * W, size: S),
  sys((-4, 1), role.cloud, "\u{F1EB}", "Communications", fn: "voice, data", ref: <t2>, w: 1.2 * W, size: S),
  sys((4, -1), role.cloud, "\u{F05B}", "Weapons systems", fn: "targeting, fire control", ref: <t3>, w: 1.2 * W, size: S),
  sys((4, 1), role.cloud, "\u{F0AC}", "Edge networks", fn: "nodes in the field", ref: <t4>, w: 1.2 * W, size: S),

  scope-header((0, -1.9), "Systems of record", sub: "each owns its facts", ref: <ch>, size: S),
  sys((0, 0), role.std, "\u{F2C1}", "Identity Management", fn: "one Identity for all",
    ref: <id>, w: 1.25 * W, size: S),
  sys((-2, -1), role.engine, "\u{F0D1}", "Logistics", fn: "people, materiel", ref: <d1>, w: W, size: S),
  sys((2, -1), role.engine, "\u{F06E}", "Intelligence", fn: "analysis, reporting", ref: <d2>, w: W, size: S),
  sys((-2, 1), role.engine, "\u{F132}", "Security", fn: "access, clearances", ref: <d3>, w: W, size: S),
  sys((2, 1), role.engine, "\u{F0F0}", "Medical", fn: "readiness, care", ref: <d4>, w: W, size: S),
  scope((<ch>, <id>, <d1>, <d2>, <d3>, <d4>), accent: role.engine),

  slot((-2, 3), <al>), slot((2, 3), <ar>),
  node(enclose: (<al>, <ar>), name: <ath>,
    align(center + horizon, stack(dir: ttb, spacing: 6pt * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.client,
        [\u{F233}  Athena · the organization's contextual memory]),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic",
        "ingests what every system records"))),
    shape: "rect", fill: palette.surface, stroke: tokens.stroke-emphasis + role.client,
    inset: 0pt, corner-radius: tokens.radius-shape),

  ..(<d1>, <d2>, <d3>, <d4>).map(d => edge(<id>, d, "-|>", stroke: feed)),
  edge(<d1>, <d2>, "-", stroke: mesh),
  edge(<d1>, <d3>, "-", stroke: mesh),
  edge(<d2>, <d4>, "-", stroke: mesh),

  edge(<d3>, (-2, 3), "-|>", snap-to: (<d3>, <ath>), stroke: ingest),
  edge(<id>, (0, 3), "-|>", snap-to: (<id>, <ath>), stroke: ingest),
  edge(<d4>, (2, 3), "-|>", snap-to: (<d4>, <ath>), stroke: ingest),

  edge(<t1>, <t2>, "-", stroke: edge-web),
  edge(<t3>, <t4>, "-", stroke: edge-web),
  edge(<t1>, (-4, -2.75), (4, -2.75), <t3>, "-", stroke: edge-web),
  edge(<t1>, <d1>, "<|-|>", stroke: edge-web),
  edge(<t2>, <d3>, "<|-|>", stroke: edge-web),
  edge(<t3>, <d2>, "<|-|>", stroke: edge-web),
  edge(<t4>, <d4>, "<|-|>", stroke: edge-web),
)
