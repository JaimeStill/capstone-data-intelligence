// events: queries, commands, and events, the three things that cross a service's boundary.
// Queries read and commands change state, over HTTP; each state-changing command emits one event,
// in the transaction that makes the change true. An event can trigger another service's command,
// so work chains across the platform: the document processor's job events trigger the workbench's
// commits, which emit the workbench's own events.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 210pt * S
#let PW = 190pt * S
#let ev(pos, accent, name, what, ref) = sys(pos, accent, "\u{F0E7}", name, fn: what, ref: ref, w: W, size: S)
#let lbl(body, ..args) = (label: ilabel(body, size: S), label-fill: palette.surface,
  label-sep: tokens.label-sep, ..args.named())
#let cause(a, b, ..args) = edge(a, b, "-|>", stroke: e-fb, ..args)
#diagram(
  spacing: (2.0 * tokens.space-between-shapes, 1.8 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.client, "\u{F002}", "Queries",
    fn: "HTTP · retrieve data",
    body: [read state, change nothing], ref: <qry>, w: PW, size: S),
  sys((0, 1), role.std, "\u{F044}", "Commands",
    fn: "HTTP · mutate state",
    body: [one transaction each; every \ change emits one event], ref: <cmd>, w: PW, size: S),
  sys((0, 2), role.cloud, "\u{F0E7}", "Events",
    fn: "the stream · announce a change",
    body: [state changed, or a workflow \ progressed: to any consumer], ref: <evt>, w: PW, size: S),
  edge(<cmd>, <evt>, "-|>", stroke: e-req, ..lbl("emits", label-side: left)),

  scope-header((1.5, -0.55), "The document processor · one job", accent: role.engine,
    ref: <ph>, size: S),
  ev((1, 0), role.engine, "job.batch", "chunks and vectors are ready", <b>),
  ev((2, 0), role.engine, "job.completed", "a manifest of every batch", <c>),
  scope((<ph>, <b>, <c>), accent: role.engine),

  sys((1, 1), role.std, "\u{F044}", "Commit the batch", fn: "a workbench command",
    ref: <c1>, w: W, size: S),
  sys((2, 1), role.std, "\u{F044}", "Finish the ingest", fn: "a workbench command",
    ref: <c2>, w: W, size: S),

  ev((1, 2), role.std, "content.batch.committed", "the batch, stored once", <bc>),
  ev((2, 2), role.std, "content.ingested", "every batch accounted for", <in>),
  scope-header((1.5, 2.6), "The workbench's own events · to any consumer", accent: role.std,
    ref: <wh>, size: S),
  scope((<bc>, <in>, <wh>), accent: role.std),

  cause(<b>, <c>, ..lbl("then")),
  cause(<b>, <c1>, ..lbl("triggers", label-side: left)),
  cause(<c>, <c2>, ..lbl("triggers", label-side: left)),
  edge(<c1>, <bc>, "-|>", stroke: e-req, ..lbl("emits", label-side: left)),
  edge(<c2>, <in>, "-|>", stroke: e-req, ..lbl("emits", label-side: left)),
)
