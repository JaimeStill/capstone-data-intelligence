// agent: the workbench's chat agent loop, answering through hybrid search. A model call through go-ai
// may ask for tools; every call passes a policy of allow, deny or ask; an ask waits for a person; the
// search tool ranks the context's chunks on words and on meaning and merges the two; results feed
// the next model call; sub-agents reach another context only with approval; sessions persist. The
// loop is built into the workbench, slated to promote into go-ai; MCP comes later.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 165pt * S
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#let half(accent, name, what) = block(width: 100%, inset: 6pt * S, radius: tokens.radius-shape,
  stroke: tokens.stroke-default + accent,
  stack(dir: ttb, spacing: 4pt * S,
    text(size: tokens.size-label * S, weight: tokens.weight-bold, fill: accent, name),
    text(size: tokens.size-label * S, fill: palette.ink, what)))
#let lbl(body, ..args) = (label: ilabel(body, size: S), label-fill: palette.surface,
  label-sep: tokens.label-sep, ..args.named())
#let note = block(width: 3.3 * W, stroke: e-wait, inset: tokens.pad-inside-shape * S, radius: tokens.radius-shape,
  stack(dir: ttb, spacing: 8pt,
    text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.gateway,
      "Built into the workbench, slated to promote into go-ai"),
    text(size: tokens.size-caption * S, fill: palette.ink,
      [on go-ai and Go's standard library alone; it promotes once its API is fleshed out. \
        MCP, for data in remote systems, comes later.])))
#stack(dir: ttb, spacing: -70pt, diagram(
  spacing: (3.0 * tokens.space-between-shapes, 1.6 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.client, "\u{F086}", "A person asks",
    fn: "in one context",
    body: [the answer streams back \ as it is written], ref: <ask>, w: W, size: S),
  sys((1, 0), role.gateway, "\u{F0E8}", "Model call",
    fn: "go-ai → the agent model",
    body: [writes the answer, \ or asks for tools], ref: <model>, w: W, size: S),
  sys((2, 0), role.std, "\u{F0E3}", "Policy",
    fn: "allow · deny · ask",
    body: [rules set on the context \ tree, inherited below], ref: <pol>, w: W, size: S),
  sys((3, 0), role.client, "\u{F0AD}", "Tools",
    fn: "see only the session's context",
    body: [search · list · read \ history · extract · save], ref: <tools>, w: W, size: S),
  sys((3, 1), role.std, "\u{F002}", "Hybrid search",
    fn: "reciprocal rank fusion",
    body: [#grid(columns: (1fr, 1fr), column-gutter: 6pt * S,
        half(role.engine, "words", [exact names, \ codes, terms]),
        half(role.client, "meaning", [each query \ embedded by go-ai]))
      merged into one ranking, \ each hit citing its source], ref: <search>, w: W, size: S),

  sys((1, 1), role.infra, "\u{F1C0}", "Sessions",
    fn: "kept in PostgreSQL",
    body: [every turn committed \ and resumable], ref: <sess>, w: W, size: S),
  sys((2, 1), role.cloud, "\u{F007}", "A person decides",
    fn: "approve, always, or deny",
    body: [the same answer resumes; \ "always" saves a rule], ref: <dec>, w: W, size: S),
  sys((3, 2), role.engine, "\u{F0C0}", "Sub-agents",
    fn: "another context, by approval",
    body: [read-only, in parallel; \ answers saved as analyses], ref: <sub>, w: W, size: S),

  edge(<ask>, <model>, "-|>", stroke: e-req),
  edge(<model>, <pol>, "-|>", stroke: e-req, ..lbl("tool call")),
  edge(<pol>, <tools>, "-|>", stroke: e-req, ..lbl("allow")),
  edge(<tools>, <search>, "-|>", stroke: e-req, ..lbl("search", label-side: left)),
  edge(<pol>, <dec>, "-|>", stroke: e-req, ..lbl("ask", label-side: left)),
  edge((2, 1), (2.5, 1), (2.5, 0), "-", snap-to: (<dec>, none), stroke: e-req, ..lbl("approve", label-pos: 0.72, label-side: right)),
  edge((3, 0), (4, 0), (4, 2), (3, 2), "-|>", snap-to: (<tools>, <sub>), stroke: e-req,
    ..lbl("sub-agent", label-pos: 0.5, label-side: left)),
  edge((3, 0), (3, -0.95), (1, -0.95), (1, 0), "-|>", snap-to: (<tools>, <model>), stroke: e-resp,
    ..lbl("results → next model call")),
  edge(<model>, <sess>, "-|>", stroke: e-aux, ..lbl("commit", label-side: left)),
),
  pad(left: 40pt, note))
