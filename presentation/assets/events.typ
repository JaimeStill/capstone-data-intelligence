// events: the event stream, zoomed in on one ingest. Every event is a CloudEvents envelope that
// names the event that caused it. The document processor's job raises queued, its batches, and
// completed; the workbench follows them, and each event it raises is caused by a job event.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 200pt * S
#let ev(pos, accent, name, what, ref) = sys(pos, accent, "\u{F0E7}", name, fn: what, ref: ref, w: W, size: S)
#let lbl(body, ..args) = (label: ilabel(body, size: S), label-fill: palette.surface,
  label-sep: tokens.label-sep, ..args.named())
#let cause(a, b, ..args) = edge(a, b, "-|>", stroke: e-fb, ..args)
#diagram(
  spacing: (2.4 * tokens.space-between-shapes, 2.0 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((1, -0.6), "The document processor · one job", accent: role.engine,
    ref: <ph>, size: S),
  ev((0, 0), role.engine, "job.queued", "the file is submitted", <q>),
  ev((1, 0), role.engine, "job.batch", "chunks and vectors", <b>),
  ev((2, 0), role.engine, "job.completed", "a manifest of every batch", <c>),
  scope((<ph>, <q>, <b>, <c>), accent: role.engine),

  scope-header((1.5, 1.55), "The workbench · follows the job", accent: role.std, ref: <wh>, size: S),
  ev((1, 2), role.std, "content.batch.committed", "the batch, stored once", <bc>),
  ev((2, 2), role.std, "content.ingested", "the manifest matches", <in>),
  scope((<wh>, <bc>, <in>), accent: role.std),

  sys((0, 2), palette.ink-muted, "\u{F1C6}", "Every event",
    fn: "a CloudEvents envelope",
    body: [source · type · subject \
      #text(fill: role.cloud)[causationid]: what caused it],
    ref: <env>, w: W, size: S),

  cause(<q>, <b>, ..lbl("then")),
  cause(<b>, <c>, ..lbl("then")),
  cause(<b>, <bc>, ..lbl("causes", label-side: left, label-pos: 0.3)),
  cause(<c>, <in>, ..lbl("causes", label-side: left, label-pos: 0.3)),
)
