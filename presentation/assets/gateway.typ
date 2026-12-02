// gateway: every model call, from the library that makes it to the host that answers it. The
// workbench calls go-ai directly; the document processor reaches it through docinfer. go-ai sends
// each request to the model gateway, agentgateway, where the consumer's key sets its priority; the
// gateway routes each model to its local host, overflows agent, vision and audio to Azure AI
// Foundry, and supports a second host per model, which waits on hardware.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#let down(a, b, x, ya, yb, ..args) = edge((x, ya), (x, yb), "-|>", snap-to: (a, b), ..args)
#diagram(
  spacing: (2.4 * tokens.space-between-shapes, 1.1 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.std, "\u{F1239}", "The workbench",
    fn: "interactive key · served first",
    body: [chat agent \ search queries], ref: <wb>, w: 190pt * S, size: S),
  sys((2, 0), role.engine, "\u{F0C5}", "The document processor",
    fn: "bulk key · served after",
    body: [vision · audio · extraction \ embedding], ref: <bun>, w: 215pt * S, size: S),
  sys((2, 1), role.std, "\u{F12E}", "docinfer",
    fn: "inference over extracted parts",
    body: [stages · batches · a result cache], ref: <di>, w: 215pt * S, size: S),
  node((0, 2), [], stroke: none, name: <ga>),
  node((2, 2), [], stroke: none, name: <gb>),
  node((1, 2), name: <goai-text>, stroke: none, fill: none, inset: tokens.pad-inside-shape,
    grid(columns: (auto, auto), column-gutter: tokens.gap-cell, align: left + top,
      text(size: 20pt * S, fill: role.std, "\u{F121}"),
      stack(dir: ttb, spacing: tokens.gap-structured-text * S,
        text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.std, "go-ai"),
        text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic",
          "the model client library both services share"),
        block(width: 300pt * S, spacing: 0pt, line(length: 100%, stroke: tokens.stroke-thin + palette.border)),
        text(size: tokens.size-caption * S, fill: palette.ink,
          [one request model, sent as an open standard: Chat Completions])))),
  node(enclose: (<ga>, <gb>, <goai-text>), [], name: <goai>, shape: "rect", fill: none, layer: -1,
    stroke: tokens.stroke-default + role.std, inset: 0pt, corner-radius: tokens.radius-shape, snap: -1),

  sys((1, 3), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "agentgateway · an Agentic AI Foundation project",
    body: [• one address per model: \
      #h(1em) agent · vision · audio · embedding \
      • a key per consumer; its class \
      #h(1em) sets priority and rate limit],
    ref: <gw>, w: 250pt * S, size: S),

  sys((0, 4), role.engine, "\u{F2DB}", "Local model hosts",
    fn: "one host per model today",
    body: [served on our own hardware], ref: <loc>, w: 190pt * S, size: S),
  sys((1, 4), role.gateway, "\u{F067}", "A second host per model",
    fn: "supported · waits on hardware",
    body: [would share that model's load], ref: <next>, w: 190pt * S, size: S),
  sys((2, 4), role.cloud, "\u{F0C2}", "Azure AI Foundry",
    fn: "overflow for agent, vision, audio",
    body: [only while a local host is down \
      or refusing; replies are marked], ref: <az>, w: 215pt * S, size: S),

  down(<wb>, <goai>, 0, 0, 2, stroke: e-req),
  down(<bun>, <di>, 2, 0, 1, stroke: e-req),
  down(<di>, <goai>, 2, 1, 2, stroke: e-req),
  down(<goai>, <gw>, 1, 2, 3, stroke: e-req),
  flow(<gw>, <loc>, label: "route", size: S),
  flow(<gw>, <next>, stroke: e-wait, size: S),
  flow(<gw>, <az>, stroke: e-fb, label: "overflow", lfill: role.cloud, size: S),
)
