// recovery: ingest and processing reporting as events, built to survive a killed replica. Each job of
// the document processor is a stream of events, from queued through its parts, batches and
// checkpoints to a final tally, which the workspace follows. When a replica dies mid-job, the work
// queue redelivers the job to another, which replays finished model results from the cache, resumes
// from the last checkpoint, and completes with a final tally that the workspace checks before it
// calls the content ingested.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 180pt * S
#let pill(body) = box(inset: (x: 7pt * S, y: 4pt * S), radius: 10pt * S,
  stroke: tokens.stroke-default + role.cloud, text(size: tokens.size-caption * S, fill: palette.ink, body))
#let step(n) = text(weight: tokens.weight-bold, fill: role.std, str(n) + " ")
#diagram(
  spacing: (3.4 * tokens.space-between-shapes, 1.5 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.cloud, "\u{F0E7}", "Work queue",
    fn: "the workspace submits each file once",
    body: [up to 5 deliveries, \ then set aside], ref: <q>, w: W, size: S),
  sys((1, 0), role.risk, "\u{F00D}", "Replica A · killed",
    fn: "mid-job",
    body: [its delivery lapses \ with the job unfinished], ref: <a>, w: W, size: S),
  sys((1, 1), role.infra, "\u{F1C0}", "Model result cache",
    fn: "PostgreSQL",
    body: [every finished model call, \ keyed by input and settings], ref: <cache>, w: W, size: S),
  sys((1, 2), role.engine, "\u{F01E}", "Replica B",
    fn: "takes the redelivered job",
    body: [starts a new attempt \ and finishes the job], ref: <b>, w: W, size: S),

  sys((2, 1), role.cloud, "\u{F0CB}", "The job's events",
    fn: "one stream per job",
    body: [#stack(dir: ttb, spacing: 5pt * S,
        pill[queued · started],
        pill[part · batch · checkpoint …],
        pill[completed + final tally])
      one writer at a time: \ two replicas can't race], ref: <subj>, w: W, size: S),

  sys((2, 2.3), role.std, "\u{F00C}", "The workspace follows",
    fn: "every event, from a saved cursor",
    body: [commits each batch once; \ ingested only when its count \ matches the final tally], ref: <chk>, w: W, size: S),

  flow(<q>, <a>, label: "delivery", size: S),
  flow(<a>, <subj>, stroke: e-fb, lfill: role.cloud, label: "appends", size: S),
  flow(<a>, <cache>, stroke: e-aux, size: S),
  edge(<q>, <b>, "-|>", stroke: e-fb, corner: "|-",
    label: ilabel([#step(1)redelivered], fill: role.cloud, size: S),
    label-side: left, label-fill: palette.surface, label-sep: tokens.label-sep),
  flow(<cache>, <b>, label: [#step(2)replayed, \ no model call], side: left, size: S),
  flow(<subj>, <b>, label: [#step(3)resume at the \ last checkpoint], side: left, size: S),
  flow(<subj>, <chk>, stroke: e-fb, lfill: role.cloud, label: [#step(4)final tally], size: S),
)
