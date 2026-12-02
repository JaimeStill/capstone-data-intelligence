// agent: Mikoshi's chat agent loop. A model call may ask for tools; every call passes a policy of
// allow, deny or ask; an ask waits for a person; results feed the next model call; sub-agents
// reach another context only with approval; sessions persist. The loop is graduating toward a
// library and is not one yet.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let W = 165pt * S
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")
#diagram(
  spacing: (1.6 * tokens.space-between-shapes, 1.4 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.client, "\u{F086}", "A person asks",
    fn: "in one context",
    body: [the answer streams back \ as it is written], ref: <ask>, w: W, size: S),
  sys((1, 0), role.gateway, "\u{F0E8}", "Model call",
    fn: "Torii's agent role",
    body: [writes the answer, \ or asks for tools], ref: <model>, w: W, size: S),
  sys((2, 0), role.std, "\u{F0E3}", "Policy",
    fn: "allow · deny · ask",
    body: [rules set on the context \ tree, inherited below], ref: <pol>, w: W, size: S),
  sys((3, 0), role.client, "\u{F0AD}", "Tools",
    fn: "see only the session's context",
    body: [search · list · read \ history · extract · save], ref: <tools>, w: W, size: S),

  sys((0, 1), role.infra, "\u{F1C0}", "Sessions",
    fn: "kept in PostgreSQL",
    body: [every turn committed \ and resumable], ref: <sess>, w: W, size: S),
  sys((2, 1), role.cloud, "\u{F007}", "A person decides",
    fn: "approve, always, or deny",
    body: [the same answer resumes; \ "always" saves a rule], ref: <dec>, w: W, size: S),
  sys((3, 1), role.engine, "\u{F0C0}", "Sub-agents",
    fn: "another context, by approval",
    body: [read-only, in parallel; \ answers saved as analyses], ref: <sub>, w: W, size: S),

  node((1.5, 2), name: <grad>, block(width: 3.4 * W,
      stack(dir: ttb, spacing: 8pt,
        text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.gateway,
          "Graduating toward a library, not one yet"),
        text(size: tokens.size-caption * S, fill: palette.ink,
          [it lives in Mikoshi, its imports held to go-ai and the standard library, so it can move out]))),
    shape: "rect", fill: none, stroke: e-wait, inset: tokens.pad-inside-shape * S,
    corner-radius: tokens.radius-shape),

  flow(<ask>, <model>, size: S),
  flow(<model>, <pol>, label: "tool call", size: S),
  flow(<pol>, <tools>, label: "allow", size: S),
  flow(<pol>, <dec>, label: "ask", size: S),
  flow(<tools>, <model>, stroke: e-resp, label: "results → next model call", bend: -28deg, size: S),
  flow(<dec>, <tools>, label: "approve", size: S),
  flow(<tools>, <sub>, label: "start a sub-agent", size: S),
  flow(<model>, <sess>, stroke: e-aux, label: "commit", size: S),
)
