// gateway: every model call, from the library that makes it to the host that answers it. The
// workbench calls go-ai directly; the document processor reaches it through docinfer. go-ai sends
// each request to the model gateway, agentgateway, where the consumer's key sets its priority; the
// gateway routes each alias to the workstation that serves it and overflows agent, vision and audio
// to Azure AI Foundry. More workstations would let the gateway balance a model's load; none exist yet.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let HW = 175pt * S
#let host(pos, alias, machine, model, ref) = sys(pos, role.engine, "\u{F2DB}", alias,
  fn: machine, body: model, ref: ref, w: HW, size: S)
#let into(a, b, corner) = edge(a, b, "-|>", corner: corner, stroke: e-req)
#diagram(
  spacing: (1.0 * tokens.space-between-shapes, 1.7 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.std, "\u{F1239}", "The workbench",
    fn: "interactive key: priority gateway access",
    body: [chat agent · search queries], ref: <wb>, w: 220pt * S, size: S),
  sys((3, 0), role.engine, "\u{F0C5}", "The document processor",
    fn: "bulk key: non-priority gateway access",
    body: [vision · audio · extraction · embedding], ref: <bun>, w: 230pt * S, size: S),
  sys((3, 1), role.std, "\u{F12E}", "docinfer",
    fn: "inference over extracted parts",
    body: [stages · batches · a result cache], ref: <di>, w: 230pt * S, size: S),

  sys((1.5, 1), role.std, "\u{F121}", "go-ai",
    fn: "the model client library both services share",
    body: [one request model, implementing the Open Responses specification \
      encodes into the gateway's native OpenAI API specification],
    ref: <goai>, w: 385pt * S, size: S),

  sys((1.5, 2), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "agentgateway · an Agentic AI Foundation project",
    body: [• one address per model: \
      #h(1em) agent · vision · audio · embedding \
      • a key per consumer; its class \
      #h(1em) sets priority and rate limit],
    ref: <gw>, w: 250pt * S, size: S),
  sys((3, 2), role.cloud, "\u{F0C2}", "Azure AI Foundry",
    fn: "overflow for agent, vision, audio",
    body: [only while a local host is down \
      or refusing; replies are marked], ref: <az>, w: 230pt * S, size: S),

  scope-header((0, 4.5), "Local model hosts", accent: role.engine,
    sub: [one workstation per model, \ on our own hardware], ref: <lh>, size: S, gap: 6pt),
  host((1, 4), "agent", "gb-10", [gpt-oss-120b], <h1>),
  host((2, 4), "vision", "gb-10", [Gemma 4 26B A4B], <h2>),
  host((1, 5), "audio", "framework", [Gemma 4 E4B], <h3>),
  host((2, 5), "embedding", "framework", [multilingual-e5-large], <h4>),
  node((0, 3), [], stroke: none, inset: 0pt),
  scope((<lh>, <h1>, <h2>, <h3>, <h4>), ref: <hosts>, accent: role.engine),

  sys((3, 4.5), palette.ink-muted, "\u{F067}", "More workstations",
    fn: "not yet: they wait on hardware",
    body: [additional workstations would enable \
      load-balancing between models],
    ref: <next>, w: 230pt * S, size: S),

  into(<wb>, <goai>, "|-"),
  edge(<bun>, <di>, "-|>", stroke: e-req),
  edge(<di>, <goai>, "-|>", stroke: e-req),
  edge(<goai>, <gw>, "-|>", stroke: e-req),
  edge((1.5, 2), (1.5, 4), "-|>", stroke: e-req, snap-to: (<gw>, <hosts>),
    label: ilabel("route", size: S), label-side: right, label-sep: 0.6em, label-fill: palette.surface),
  flow(<gw>, <az>, stroke: e-fb, label: "overflow", lfill: role.cloud, size: S),
)
