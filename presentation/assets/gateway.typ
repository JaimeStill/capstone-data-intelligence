// gateway: every model call, from the library that makes it to the host that answers it. The
// workbench calls go-ai directly; the document processor reaches it through docinfer. go-ai sends
// each request to the model gateway, agentgateway, where the consumer's key sets its priority; the
// gateway routes each alias to the workstation that serves it and overflows agent, vision and audio
// to Azure AI Foundry. More workstations would let the gateway balance a model's load; none exist yet.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let HW = 230pt * S
#let down(a, b, x, ya, yb, ..args) = edge((x, ya), (x, yb), "-|>", snap-to: (a, b), ..args)
#let host(x, alias, machine, model, ref) = sys((x, 6), role.engine, "\u{F2DB}", alias,
  fn: machine, body: model, ref: ref, w: HW, size: S)
#diagram(
  spacing: (0.8 * tokens.space-between-shapes, 1.0 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.std, "\u{F1239}", "The workbench",
    fn: "interactive key: priority gateway access",
    body: [chat agent · search queries], ref: <wb>, w: 230pt * S, size: S),
  sys((3, 0), role.engine, "\u{F0C5}", "The document processor",
    fn: "bulk key: non-priority gateway access",
    body: [vision · audio · extraction · embedding], ref: <bun>, w: 230pt * S, size: S),
  sys((3, 1), role.std, "\u{F12E}", "docinfer",
    fn: "inference over extracted parts",
    body: [stages · batches · a result cache], ref: <di>, w: 230pt * S, size: S),

  node((0, 2), [], stroke: none, name: <ga>),
  node((3, 2), [], stroke: none, name: <gb>),
  node((1.5, 2), name: <goai-text>, stroke: none, fill: none, inset: tokens.pad-inside-shape,
    grid(columns: (auto, auto), column-gutter: tokens.gap-cell, align: left + top,
      text(size: 20pt * S, fill: role.std, "\u{F121}"),
      stack(dir: ttb, spacing: tokens.gap-structured-text * S,
        text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.std, "go-ai"),
        text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic",
          "the model client library both services share"),
        block(width: 320pt * S, spacing: 0pt, line(length: 100%, stroke: tokens.stroke-thin + palette.border)),
        text(size: tokens.size-caption * S, fill: palette.ink, {
          set par(leading: 0.85em)
          [one request model, implementing the Open Responses specification \
            encodes into the gateway's native OpenAI API specification]
        })))),
  node(enclose: (<ga>, <gb>, <goai-text>), [], name: <goai>, shape: "rect", fill: none, layer: -1,
    stroke: tokens.stroke-default + role.std, inset: 0pt, corner-radius: tokens.radius-shape, snap: -1),

  sys((1.5, 3), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "agentgateway · an Agentic AI Foundation project",
    body: [• one address per model: \
      #h(1em) agent · vision · audio · embedding \
      • a key per consumer; its class \
      #h(1em) sets priority and rate limit],
    ref: <gw>, w: 250pt * S, size: S),
  sys((3, 3), role.cloud, "\u{F0C2}", "Azure AI Foundry",
    fn: "overflow for agent, vision, audio",
    body: [only while a local host is down \
      or refusing; replies are marked], ref: <az>, w: 190pt * S, size: S),

  scope-header((1.5, 5), "Local model hosts", accent: role.engine,
    sub: "one workstation per model, on our own hardware", ref: <lh>, size: S, gap: 6pt),
  host(0, "agent", "gb-10", [gpt-oss-120b], <h1>),
  host(1, "vision", "gb-10", [Gemma 4 26B A4B], <h2>),
  host(2, "audio", "framework", [Gemma 4 E4B], <h3>),
  host(3, "embedding", "framework", [multilingual-e5-large], <h4>),
  node((0, 4), [], stroke: none, inset: 0pt),
  node((0, 7), [], stroke: none, inset: 0pt),
  scope((<lh>, <h1>, <h2>, <h3>, <h4>), ref: <hosts>, accent: role.engine),

  sys((1.5, 8), palette.ink-muted, "\u{F067}", "More workstations",
    fn: "not yet: they wait on hardware",
    body: [additional workstations would enable load-balancing between models],
    ref: <next>, w: 400pt * S, size: S),

  down(<wb>, <goai>, 0, 0, 2, stroke: e-req),
  down(<bun>, <di>, 3, 0, 1, stroke: e-req),
  down(<di>, <goai>, 3, 1, 2, stroke: e-req),
  down(<goai>, <gw>, 1.5, 2, 3, stroke: e-req),
  down(<gw>, <hosts>, 1.5, 3, 5, stroke: e-req, label: ilabel("route", size: S),
    label-side: right, label-sep: 0.6em, label-fill: palette.surface),
  flow(<gw>, <az>, stroke: e-fb, label: "overflow", lfill: role.cloud, size: S),
)
