// ingestfixes: one task on 2 December tracing three defects found processing sample files to the
// libraries where they began, then carrying the fixes back through six repositories in release
// order: three libraries, then the model-stage library on the model client, then the document
// processor's image on all four, then the container stack pinning it, merged after a live run two
// hours after the brief.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 160pt * S
#diagram(
  spacing: (2.6 * tokens.space-between-shapes, 1.6 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 1), role.client, "\u{F007}", "One task",
    fn: "brief approved · 08:03",
    body: [three defects found \ processing sample files], ref: <brief>, w: W, size: S),

  sys((1, 0), role.engine, "\u{F02D}", "docproc",
    fn: "v0.13.0 · 08:54",
    body: [a file's media type], ref: <proc>, w: W, size: S),
  sys((1, 1), role.engine, "\u{F02D}", "go-web-sdk",
    fn: "v0.21.0 · 08:56",
    body: [untyped uploads], ref: <web>, w: W, size: S),
  sys((1, 2), role.engine, "\u{F02D}", "go-ai",
    fn: "v0.7.0 · 08:58",
    body: [transcription order], ref: <ai>, w: W, size: S),

  sys((2, 2), role.engine, "\u{F02D}", "docinfer",
    fn: "v0.8.0 · 09:08",
    body: [transcript cache key], ref: <inf>, w: W, size: S),

  sys((2, 1), role.engine, "\u{F0C5}", "Document processor",
    fn: "image/v0.1.1 · 09:17",
    body: [all 4 dependencies updated], ref: <bun>, w: W, size: S),

  sys((3, 1), role.client, "\u{F1B3}", "The container stack",
    fn: "pins the image · 09:25",
    body: [the system on image 0.1.1], ref: <root>, w: W, size: S),

  sys((3, 2), role.std, "\u{F00C}", "Merged",
    fn: "10:03",
    body: [after a live run \ on the sample files], ref: <done>, w: W, size: S),

  edge(<brief>, <proc>, "-|>", corner: "|-", stroke: e-req),
  flow(<brief>, <web>, size: S),
  edge(<brief>, <ai>, "-|>", corner: "|-", stroke: e-req),
  flow(<ai>, <inf>, size: S),
  edge(<proc>, <bun>, "-|>", corner: "-|", stroke: e-req),
  flow(<web>, <bun>, size: S),
  flow(<inf>, <bun>, size: S),
  flow(<bun>, <root>, size: S),
  flow(<root>, <done>, size: S),
)
