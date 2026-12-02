// torii: the model gateway. Each consumer holds its own key, whose class sets the priority its
// requests get; the gateway routes each alias to its local host, overflows agent, vision and audio
// to Azure AI Foundry, and supports a second host per alias, which waits on hardware.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#diagram(
  spacing: (2.6 * tokens.space-between-shapes, 0.9 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.client, "\u{F007}", "Interactive key",
    fn: "a person waiting on an answer",
    body: [priority: served first], ref: <ia>, w: 175pt * S, size: S),
  sys((0, 2), role.client, "\u{F1B3}", "Bulk key",
    fn: "Bunrei's ingest, thousands of parts",
    body: [priority: served after], ref: <bk>, w: 175pt * S, size: S),

  sys((1, 1), role.gateway, "\u{F0E8}", "Torii",
    fn: "one keyed endpoint",
    body: [• one address per model alias: \
      #h(1em) agent · vision · audio · embedding \
      • a key per consumer \
      • the key's class sets its priority \
      #h(1em) and its rate limit], ref: <gw>, w: 235pt * S, size: S),

  sys((2, 0), role.engine, "\u{F2DB}", "Local model hosts",
    fn: "one host per alias today",
    body: [models served on our own hardware], ref: <loc>, w: 200pt * S, size: S),
  sys((2, 1), role.gateway, "\u{F067}", "Second host per alias",
    fn: "supported · waits on hardware",
    body: [would share that alias's load], ref: <next>, w: 200pt * S, size: S),
  sys((2, 2), role.cloud, "\u{F0C2}", "Azure AI Foundry",
    fn: "overflow for agent, vision, audio",
    body: [only while a local host is down \
      or refusing; replies are marked], ref: <az>, w: 200pt * S, size: S),

  flow(<ia>, <gw>, size: S),
  flow(<bk>, <gw>, size: S),
  flow(<gw>, <loc>, label: "route", size: S),
  flow(<gw>, <next>, stroke: e-wait, size: S),
  flow(<gw>, <az>, stroke: e-fb, label: "overflow", lfill: role.cloud, size: S),
)
