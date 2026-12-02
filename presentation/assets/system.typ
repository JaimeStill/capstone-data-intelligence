// system: the capstone in one picture. The web client calls the workspace; the workspace calls the
// document processor over HTTP and follows its job events on a durable event stream; both services
// call every model through the model gateway, and each owns its data in its own database.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#diagram(
  spacing: (2.8 * tokens.space-between-shapes, 1.6 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((2, 0), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "one keyed endpoint for every model call",
    body: [agent · vision · audio · embedding], ref: <gw>, w: 230pt * S, size: S),

  sys((0, 1), role.client, "\u{F0AC}", "Web client",
    fn: "the UI, served by the workspace",
    body: [• context tree · upload \
      • search · chat], ref: <web>, w: 150pt * S, size: S),
  sys((1, 1), role.std, "\u{F1C0}", "The workspace",
    fn: "knowledge system of record",
    body: [• contexts over files and records \
      • hybrid search · chat agent \
      • ingest: follows job events], ref: <mik>, w: 205pt * S, size: S),
  sys((3, 1), role.engine, "\u{F0C5}", "The document processor",
    fn: "bytes in, chunks and vectors out",
    body: [• takes each file apart \
      • runs the model stages \
      • never knows its caller], ref: <bun>, w: 190pt * S, size: S),

  sys((2, 2), role.cloud, "\u{F0E7}", "Event stream",
    fn: "durable · CloudEvents", ref: <nats>, w: 150pt * S, size: S),
  sys((2, 3), role.infra, "\u{F1C0}", "Each service's own data",
    fn: "a database and storage of its own", ref: <store>, w: 200pt * S, size: S),

  flow(<web>, <mik>, label: "HTTP", size: S),
  flow(<mik>, <bun>, label: "HTTP · submit a file", size: S),
  flow(<mik>, <gw>, label: "agent · embedding", size: S),
  flow(<bun>, <gw>, label: "all four models", size: S),
  flow(<bun>, <nats>, stroke: e-fb, label: "job events", lfill: role.cloud, size: S),
  flow(<nats>, <mik>, stroke: e-fb, label: "follow", lfill: role.cloud, size: S),
  edge(<mik>, <store>, "-|>", stroke: e-aux, corner: "|-"),
  edge(<bun>, <store>, "-|>", stroke: e-aux, corner: "|-"),
)
