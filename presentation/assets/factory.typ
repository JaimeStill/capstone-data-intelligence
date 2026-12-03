// factory: how the agentic software factory emerged over time. Work shifted from an agent assisting a
// developer, through a laid foundation, to planned and verified tasks with two touches, and keeps
// improving with every retro. Beneath, the method it runs: set the long-term goal, plan the steps
// back from it, take one step at a time, and review and adjust after each.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 160pt * S
#let lbl(body, ..args) = (label: ilabel(body, size: S), label-fill: palette.surface,
  label-sep: tokens.label-sep, ..args.named())
#diagram(
  spacing: (1.8 * tokens.space-between-shapes, 1.5 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((1.5, -0.8), "Emerged over time · not overnight", ref: <th>, size: S),
  sys((0, 0), role.client, "\u{F007}", "Developer-assisted",
    fn: "from 30 Jun",
    body: [the agent beside the \ developer; about seven \ stops per task], ref: <e1>, w: W, size: S),
  sys((1, 0), role.std, "\u{F0E3}", "A foundation",
    fn: "from 19 Aug",
    body: [principles, libraries, \ and standards to \ build against], ref: <e2>, w: W, size: S),
  sys((2, 0), role.gateway, "\u{F013}", "Planned and verified",
    fn: "from 1 Oct",
    body: [two touches: approve \ the plan, accept the \ verified result], ref: <e3>, w: W, size: S),
  sys((3, 0), role.cloud, "\u{F021}", "Still improving",
    fn: "every task, to this day",
    body: [each retro becomes \ a design change \ or a check], ref: <e4>, w: W, size: S),
  scope((<th>, <e1>, <e2>, <e3>, <e4>), accent: palette.border),

  scope-header((1.5, 1.2), "The method · planned from the goal back", accent: role.std, ref: <mh>, size: S),
  sys((0, 2), role.std, "\u{F140}", "The long-term goal",
    fn: "where the work ends up",
    body: [conceptual \ architecture and \ requirements first], ref: <m1>, w: W, size: S),
  sys((1, 2), role.std, "\u{F0CB}", "Plan back from it",
    fn: "the incremental steps",
    body: [each step small \ enough to build \ and verify], ref: <m2>, w: W, size: S),
  sys((2, 2), role.engine, "\u{F121}", "One step at a time",
    fn: "the agent builds",
    body: [reviewed against \ the standards \ and the plan], ref: <m3>, w: W, size: S),
  sys((3, 2), role.cloud, "\u{F021}", "Review and adjust",
    fn: "velocity and course",
    body: [the next step, \ or a correction \ to the plan], ref: <m4>, w: W, size: S),
  node((2.5, 3), [], stroke: none, inset: 0pt, name: <ml>),
  scope((<mh>, <m1>, <m2>, <m3>, <m4>, <ml>), accent: role.std),

  edge(<e1>, <e2>, "-|>", stroke: e-req),
  edge(<e2>, <e3>, "-|>", stroke: e-req),
  edge(<e3>, <e4>, "-|>", stroke: e-req),
  edge(<m1>, <m2>, "-|>", stroke: e-req),
  edge(<m2>, <m3>, "-|>", stroke: e-req),
  edge(<m3>, <m4>, "-|>", stroke: e-req),
  edge((3, 2), (3, 3), (2, 3), (2, 2), "-|>", snap-to: (<m4>, <m3>), stroke: e-fb,
    ..lbl("the next step")),
)
