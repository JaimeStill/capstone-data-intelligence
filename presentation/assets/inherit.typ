// inherit: what one capability builds, the next inherits. The workspace and the document
// processor, generated from the service template and running, pushed their gaps down into one
// library per concern, released by tag, 64 releases of them; a new capability starts with all of
// them at once, pinned.
#import "design/sv2.typ": *
#show: canvas

#let S = 2.0
#let W = 118pt * S
#let G = 0.9 * tokens.space-between-shapes
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")

#let cell(accent, what, lib) = block(
  width: 100%, inset: 8pt * S, radius: tokens.radius-shape, stroke: tokens.stroke-default + accent,
  stack(dir: ttb, spacing: 6pt * S,
    text(size: tokens.size-caption * S, fill: palette.ink, what),
    text(size: tokens.size-label * S, weight: tokens.weight-bold, fill: accent, lib)))

#let built(glyph, title) = block(
  width: 100%, inset: tokens.pad-inside-shape * S, radius: tokens.radius-shape,
  stroke: tokens.stroke-default + role.std,
  align(left, grid(columns: (auto, auto), column-gutter: tokens.gap-cell,
    text(size: 20pt * S, fill: role.std, glyph),
    stack(dir: ttb, spacing: tokens.gap-structured-text * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.std, title),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic",
        [generated from the service \ template · running])))))

#diagram(
  spacing: (G, 1.7 * tokens.space-between-shapes),
  mark-scale: 130%,

  node((0.6, 0), name: <built>, shape: "rect", fill: none, stroke: none, inset: 0pt,
    grid(columns: (1.95 * W, 1.95 * W), column-gutter: G,
      built("\u{F1C0}", "The workspace"),
      built("\u{F0C5}", "The document processor"))),
  node((2.6, 0), name: <new>,
    block(width: 1.75 * W, align(left, grid(columns: (auto, auto), column-gutter: tokens.gap-cell,
      text(size: 20pt * S, fill: role.gateway, "\u{F067}"),
      stack(dir: ttb, spacing: tokens.gap-structured-text * S,
        text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.gateway, "A new capability"),
        text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic",
          [starts with all of them, pinned]))))),
    shape: "rect", fill: palette.surface, stroke: e-wait,
    inset: tokens.pad-inside-shape * S, corner-radius: tokens.radius-shape),

  scope-header((1.5, 2), "One library per concern · released by tag", ref: <lh>, size: S),
  node((1.5, 3), name: <libs>,
    block(width: 4 * W + 3 * G + 60pt * S,
      grid(columns: (1fr,) * 5, rows: (auto, auto), column-gutter: 8pt * S, row-gutter: 8pt * S,
        cell(role.std, [composition, \ lifecycle], "Composition"),
        cell(role.std, [HTTP, errors, \ resumable upload], "Web service"),
        cell(role.std, [events, outbox, \ work queues], "Messaging"),
        cell(role.std, [SQL, \ migrations], "Database"),
        cell(role.std, [object \ storage], "Storage"),
        cell(role.engine, [one model client], [Model client \ + gateway]),
        cell(role.engine, [document \ extraction], "Extraction"),
        cell(role.engine, [OCR, vision, \ transcription, embedding], "Model stages"),
        cell(role.engine, [traces \ and metrics], "Telemetry"),
        cell(role.client, [web-native \ client], [Foundation \ Components \ Runtime]))),
    shape: "rect", fill: none, stroke: none, inset: 0pt),
  scope((<lh>, <libs>), accent: role.std),

  node((0.6, 2), [], name: <ta>, shape: "rect", inset: 0pt, stroke: none, fill: none),
  node((2.6, 2), [], name: <tn>, shape: "rect", inset: 0pt, stroke: none, fill: none),
  flow(<built>, <ta>, label: [gaps went down a layer: \ 64 releases], side: right, size: S),
  flow(<new>, <tn>, stroke: e-wait, label: "all at once", lfill: role.gateway, side: right, size: S),
)
