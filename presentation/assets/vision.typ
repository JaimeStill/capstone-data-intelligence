// vision: where Elemental Architecture leads. One organization's data platform, spanning
// headquarters at home and elements forward across the globe in DDIL conditions. Identity
// Management sits at the centre of the home systems of record, and the forward sensor platforms and
// weapons systems register with it; the enterprise network and communications join home and
// forward; Athena beneath is the organization's contextual memory. One signal is traced in yellow:
// sensed forward, relayed by an edge network, carried home, fused by Intelligence with Geospatial,
// and remembered by Athena. The organization federates with other organizations' data platforms
// through the same queries, commands, and events.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.75
#let W = 152pt * 1.5
#let spoke = tokens.stroke-default + role.std
#let ddil = (paint: role.cloud, thickness: tokens.stroke-emphasis, dash: "dashed")
#let link = tokens.stroke-default + role.gateway
#let signal = (paint: role.infra, thickness: 1.8 * tokens.stroke-emphasis)
#let step(body) = (label: ilabel(body, fill: role.infra, size: S), label-fill: palette.surface,
  label-sep: tokens.label-sep, mark-scale: 55%)
#let hdr(pos, title, accent: palette.ink-muted, sub: none, ref: none) = node(pos, name: ref,
  box(width: W, height: 26pt * S, place(center + horizon, box(width: 3 * W, align(center,
    stack(dir: ttb, spacing: 3pt * S,
      text(size: tokens.size-label * S, weight: tokens.weight-bold, fill: accent, upper(title)),
      if sub != none { text(size: tokens.size-label * S, fill: palette.ink-subtle, sub) }))))),
  stroke: none, fill: none, inset: 0pt)
#let slot(pos, ref) = node(pos, [], width: W, height: 30pt * 1.5, stroke: none, inset: 0pt, name: ref)
#diagram(
  spacing: (2.6 * tokens.space-between-shapes, 3.6 * tokens.space-between-shapes),
  mark-scale: 120%,

  hdr((2, -0.15), "One organization's data platform",
    sub: "in yellow, one signal: sensed forward, remembered at home", ref: <oh>),

  hdr((1, 0.45), "Headquarters · at home", accent: role.engine,
    sub: "systems of record, each owning its facts", ref: <hh>),
  sys((0, 1), role.engine, "\u{F0D1}", "Logistics", fn: "people, materiel", body: [what is where], ref: <log>, w: W, size: S),
  sys((1, 1), role.engine, "\u{F0C0}", "Personnel", fn: "assignments, readiness", body: [who is where], ref: <per>, w: W, size: S),
  sys((2, 1), role.engine, "\u{F0F0}", "Medical", fn: "care, fitness", body: [fit to deploy], ref: <med>, w: W, size: S),
  sys((0, 2), role.engine, "\u{F132}", "Security", fn: "access, clearances", body: [who may see what], ref: <sec>, w: W, size: S),
  sys((1, 2), role.std, "\u{F2C1}", "Identity Management", fn: "every person and platform",
    body: [minted once, used by all], ref: <id>, w: 1.3 * W, size: S),
  sys((-0.25, 3), role.engine, "\u{F278}", "Geospatial", fn: "authoritative places", body: [the common map], ref: <geo>, w: W, size: S),
  sys((1, 3), role.engine, "\u{F06E}", "Intelligence", fn: "fusion, reporting", body: [what it means], ref: <int>, w: W, size: S),
  slot((0, 4), <al>), slot((2, 4), <ar>),
  node(enclose: (<al>, <ar>), name: <ath>,
    align(center + horizon, stack(dir: ttb, spacing: 5pt * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.client,
        [\u{F233}  Athena · the organization's contextual memory]),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic",
        "ingests what every system records"))),
    shape: "rect", fill: palette.surface, stroke: tokens.stroke-emphasis + role.client,
    inset: 0pt, corner-radius: tokens.radius-shape),
  scope((<hh>, <log>, <per>, <med>, <sec>, <id>, <geo>, <int>, <ath>), ref: <hq>, accent: role.engine),

  sys((3, 3), role.gateway, "\u{F0E8}", "Enterprise network", fn: "carries data home",
    body: [the home backbone], ref: <net>, w: 1.2 * W, size: S),
  sys((3, 4), role.gateway, "\u{F1EB}", "Communications", fn: "home and forward",
    body: [voice and data links], ref: <com>, w: 1.2 * W, size: S),

  hdr((4, 0.45), "Forward · across the globe", accent: role.cloud,
    sub: [DDIL: denied, disrupted, \ intermittent, limited], ref: <fh>),
  sys((4, 1), role.cloud, "\u{F05B}", "Weapons systems", fn: "targeting, fire control", body: [act on what is known], ref: <wpn>, w: W, size: S),
  sys((4, 2), role.cloud, "\u{F072}", "Sensor platforms", fn: "drones, vehicles", body: [see the battlespace], ref: <sen>, w: W, size: S),
  sys((4, 3), role.cloud, "\u{F0AC}", "Edge networks", fn: "relay from the field", body: [store and forward], ref: <edg>, w: W, size: S),
  sys((4, 4), role.cloud, "\u{F0C0}", "Deployed units", fn: "teams, ships, aircraft", body: [people in the field], ref: <dep>, w: W, size: S),
  scope((<fh>, <wpn>, <sen>, <edg>, <dep>), ref: <fw>, accent: role.cloud),

  node(enclose: (<oh>, <hq>, <fw>, <net>, <com>), name: <org>, [], shape: "rect", fill: none,
    stroke: (paint: palette.ink-muted, thickness: tokens.stroke-thin, dash: "dashed"),
    inset: 1.6 * tokens.pad-inside-container, corner-radius: tokens.radius-container),

  node((2, 5.25), name: <oth>, stroke: none, fill: none, inset: 0pt,
    box(width: W, height: 46pt * S, place(center + horizon,
      box(width: 3.2 * W, height: 46pt * S, fill: palette.surface, radius: tokens.radius-shape,
        stroke: (paint: palette.ink-muted, thickness: tokens.stroke-emphasis, dash: "dashed"),
        align(center + horizon, stack(dir: ttb, spacing: 5pt * S,
          text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: palette.ink-muted,
            "Other Organizational Data Platforms"),
          text(size: tokens.size-label * S, fill: palette.ink-subtle, style: "italic",
            [federated through queries, commands, and events]))))))),

  ..(<log>, <per>, <med>, <sec>, <int>).map(d => edge(<id>, d, "-|>", stroke: spoke)),
  edge(<sen>, <id>, "-|>", stroke: ddil,
    label: ilabel("registered", fill: role.cloud, size: S), label-pos: 0.12, label-side: right,
    label-fill: palette.surface, label-sep: tokens.label-sep),
  edge(<wpn>, (3, 1), (3, 2), "-", snap-to: (<wpn>, none), stroke: ddil),

  edge(<sen>, <edg>, "-|>", stroke: signal, ..step("1 sense"), label-side: right),
  edge(<edg>, <net>, "-|>", stroke: signal, ..step("2 relay"), label-side: left),
  edge(<net>, <int>, "-|>", stroke: signal, ..step("3 carry home"), label-side: left),
  edge(<geo>, <int>, "-|>", stroke: signal, ..step("4 fuse"), label-side: left),
  edge((1, 3), (1, 4), "-|>", snap-to: (<int>, <ath>), stroke: signal, ..step("5 remember"), label-side: right),

  edge(<net>, <com>, "<|-|>", stroke: link),
  edge(<com>, <dep>, "<|-|>", stroke: ddil),
  edge(<edg>, <dep>, "<|-|>", stroke: ddil),

  edge((2, 4), (2, 5.25), "<|-|>", snap-to: (<org>, <oth>), stroke: tokens.stroke-emphasis + palette.ink-muted),
)
