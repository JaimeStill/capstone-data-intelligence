// inherit: reusable features standardized at each layer. Each concern a service needs is a library,
// released by tag; Athena takes them up one package at a time, as each is next touched, and a new
// capability generated from the service template starts with them, pinned.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let W = 150pt * S
#let G = 0.9 * tokens.space-between-shapes
#let e-plan = (paint: role.client, thickness: tokens.stroke-emphasis, dash: "dashed")

#let cell(accent, what, lib) = block(
  width: 100%, inset: 8pt * S, radius: tokens.radius-shape, stroke: tokens.stroke-default + accent,
  stack(dir: ttb, spacing: 6pt * S,
    text(size: tokens.size-caption * S, fill: palette.ink, what),
    text(size: tokens.size-label * S, weight: tokens.weight-bold, fill: accent, lib)))

#diagram(
  spacing: (G, 1.3 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0.5, 0), role.client, "\u{F233}", "Athena",
    fn: "takes up a package as each is next touched",
    body: [the web client last], ref: <ath>, w: 2 * W, size: S),
  sys((2.5, 0), role.gateway, "\u{F067}", "A new capability",
    fn: "generated from the service template",
    body: [starts with upload, events, storage, \ migrations, and the model client, pinned], ref: <new>, w: 2 * W, size: S),

  scope-header((1.5, 2), "One library per concern · released by tag", ref: <lh>, size: S),
  node((1.5, 3), name: <libs>,
    block(width: 4 * W + 3 * G + 100pt * S,
      grid(columns: (1fr,) * 5, rows: (auto, auto), column-gutter: 8pt * S, row-gutter: 8pt * S,
        cell(role.std, [composition, \ lifecycle], "go-core"),
        cell(role.std, [HTTP, errors, \ resumable upload], "go-web-sdk"),
        cell(role.std, [events, outbox, \ work queues], "go-messaging"),
        cell(role.std, [SQL, \ migrations], [go-database \ sqlate]),
        cell(role.std, [object \ storage], "go-storage"),
        cell(role.engine, [one model client], [go-ai + Torii]),
        cell(role.engine, [document \ extraction], "docproc"),
        cell(role.engine, [OCR, vision, \ transcription, embedding], "docinfer"),
        cell(role.engine, [traces \ and metrics], "go-observability"),
        cell(role.client, [web-native \ client], [web-foundation \ web-components \ web-app-sdk]))),
    shape: "rect", fill: none, stroke: none, inset: 0pt),
  scope((<lh>, <libs>), accent: role.std),

  node((0.5, 2), [], name: <ta>, shape: "rect", inset: 0pt, stroke: none, fill: none),
  node((2.5, 2), [], name: <tn>, shape: "rect", inset: 0pt, stroke: none, fill: none),
  flow(<ath>, <ta>, stroke: e-plan, label: "one at a time", side: left, size: S),
  flow(<new>, <tn>, label: "all at once", side: right, size: S),
)
