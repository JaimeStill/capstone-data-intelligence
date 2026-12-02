// system: the system in one picture. The workbench serves its own web client and calls the
// document processor over HTTP, following its job events on a durable event stream; both services
// call every model through the model gateway; the shared services are one database server and one
// blob store, on which each service owns its own database and buckets.
#import "design/sv2.typ": *
#show: canvas

#let S = 2.0
#let owned(accent, body) = text(fill: accent, body)
#let step(a, b, corner, label, stroke: e-req, lfill: palette.ink-muted, side: left, pos: 0.5) = edge(
  a, b, "-|>", corner: corner, stroke: stroke,
  label: ilabel(label, fill: lfill, size: S),
  label-side: side, label-pos: pos,
  label-fill: palette.surface, label-sep: tokens.label-sep)
#diagram(
  spacing: (1.6 * tokens.space-between-shapes, 1.8 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((3, 0), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "one keyed endpoint for every model call",
    body: [agent · vision · audio · embedding], ref: <gw>, w: 230pt * S, size: S),

  sys((0, 1), role.client, "\u{F0AC}", "Web client",
    fn: "embedded in the workbench",
    body: [• context tree · upload \
      • search · chat], ref: <web>, w: 150pt * S, size: S),
  sys((2, 1), role.std, "\u{F1239}", "Workbench service",
    fn: "where the knowledge lives",
    body: [• contexts over files and records \
      • hybrid search · chat agent \
      • ingest: follows job events], ref: <svc>, w: 205pt * S, size: S),
  scope-header((1, 0.45), "The workbench", accent: role.std, ref: <wbh>, size: S),
  scope((<web>, <svc>, <wbh>), ref: <wb>, accent: role.std),

  sys((4, 1), role.engine, "\u{F0C5}", "The document processor",
    fn: "bytes in, chunks and vectors out",
    body: [• takes each file apart \
      • runs the model stages \
      • never knows its caller], ref: <bun>, w: 190pt * S, size: S),

  sys((3, 2), role.cloud, "\u{F0E7}", "Event stream",
    fn: "durable · CloudEvents", ref: <nats>, w: 150pt * S, size: S),

  sys((2, 3), role.infra, "\u{F1C0}", "Database server",
    fn: "one server, a database per service",
    body: [• #owned(role.std)[the workbench's database] \
      • #owned(role.engine)[the processor's database]], ref: <db>, w: 205pt * S, size: S),
  sys((4, 3), role.infra, "\u{F07C}", "Blob storage",
    fn: "one store, buckets per service",
    body: [• #owned(role.std)[the workbench's buckets] \
      • #owned(role.engine)[the processor's buckets]], ref: <blob>, w: 190pt * S, size: S),
  scope-header((3, 2.62), "Shared services", accent: role.infra, ref: <dlh>, size: S),
  scope((<db>, <blob>, <dlh>), ref: <dl>, accent: role.infra),

  flow(<web>, <svc>, label: "HTTP", size: S),
  flow(<svc>, <bun>, label: "HTTP · submit a file", size: S),
  step(<svc>, <gw>, "|-", "agent · embedding", side: left, pos: 0.25),
  step(<bun>, <gw>, "|-", "all four models", side: right),
  step(<bun>, <nats>, "|-", "job events", stroke: e-fb, lfill: role.cloud, side: right),
  step(<nats>, <svc>, "-|", "follow", stroke: e-fb, lfill: role.cloud),
)
