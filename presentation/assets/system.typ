// system: the capstone in one picture. The web client calls Mikoshi; Mikoshi calls Bunrei over
// HTTP and follows its job events on NATS JetStream; both services call every model through the
// Torii gateway, and keep their data in PostgreSQL and an S3 object store.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#diagram(
  spacing: (2.8 * tokens.space-between-shapes, 1.6 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((2, 0), role.gateway, "\u{F0E8}", "Torii · model gateway",
    fn: "one keyed endpoint for every model call",
    body: [agent · vision · audio · embedding], ref: <torii>, w: 230pt * S, size: S),

  sys((0, 1), role.client, "\u{F0AC}", "Web client",
    fn: "the UI, served by Mikoshi",
    body: [• context tree · upload \
      • search · chat], ref: <web>, w: 150pt * S, size: S),
  sys((1, 1), role.std, "\u{F1C0}", "Mikoshi",
    fn: "knowledge system of record",
    body: [• contexts over files and records \
      • hybrid search · chat agent \
      • ingest: follows Bunrei's jobs], ref: <mik>, w: 205pt * S, size: S),
  sys((3, 1), role.engine, "\u{F0C5}", "Bunrei",
    fn: "bytes in, chunks and vectors out",
    body: [• takes each file apart \
      • runs the model stages \
      • never knows its caller], ref: <bun>, w: 190pt * S, size: S),

  sys((2, 2), role.cloud, "\u{F0E7}", "NATS JetStream",
    fn: "durable event streams", ref: <nats>, w: 150pt * S, size: S),
  sys((2, 3), role.infra, "\u{F1C0}", "PostgreSQL + pgvector · S3",
    fn: "each service its own database", ref: <store>, w: 200pt * S, size: S),

  flow(<web>, <mik>, label: "HTTP", size: S),
  flow(<mik>, <bun>, label: "HTTP · submit a file", size: S),
  flow(<mik>, <torii>, label: "agent · embedding", size: S),
  flow(<bun>, <torii>, label: "all four roles", size: S),
  flow(<bun>, <nats>, stroke: e-fb, label: "job events", lfill: role.cloud, size: S),
  flow(<nats>, <mik>, stroke: e-fb, label: "follow", lfill: role.cloud, size: S),
  edge(<mik>, <store>, "-|>", stroke: e-aux, corner: "|-"),
  edge(<bun>, <store>, "-|>", stroke: e-aux, corner: "|-"),
)
