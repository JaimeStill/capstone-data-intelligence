// libraries: two thin services over a shared library stack. Each service's own code is the top
// row; the client stack, the processing and model libraries, and the platform libraries beneath
// are shared. Mikoshi's agent loop is drawn as graduating, not yet a library.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let W = 125pt * S
#let G = 0.9 * tokens.space-between-shapes
#let e-wait = (paint: role.gateway, thickness: tokens.stroke-emphasis, dash: "dotted")

#let cell(name, what) = block(
  width: 100%, inset: 8pt * S, radius: tokens.radius-shape, stroke: tokens.stroke-default + role.std,
  stack(dir: ttb, spacing: 6pt * S,
    text(size: tokens.size-label * S, weight: tokens.weight-bold, fill: role.std, name),
    text(size: tokens.size-caption * S, fill: palette.ink, what)))

#diagram(
  spacing: (G, 1.7 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0.5, 0), role.gateway, "\u{F1C0}", "Mikoshi",
    fn: "its own domains only",
    body: [contexts · items · search · chat], ref: <mik>, w: 2 * W, size: S),
  sys((2.5, 0), role.gateway, "\u{F0C5}", "Bunrei",
    fn: "its own domains only",
    body: [jobs · uploads · profiles], ref: <bun>, w: 2 * W, size: S),

  sys((0, 1), role.client, "\u{F0AC}", "Web client stack",
    fn: "four packages", ref: <web>, w: W, size: S),
  node((1, 1), name: <loop>, block(width: W + 20pt * S, stack(dir: ttb, spacing: 5pt * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.gateway, "Agent loop"),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", "graduating, in Mikoshi"))),
    shape: "rect", fill: none, stroke: e-wait, inset: tokens.pad-inside-shape * S,
    corner-radius: tokens.radius-shape),
  sys((2, 1), role.engine, "\u{F0EB}", "docinfer",
    fn: "the model stages", ref: <inf>, w: W, size: S),
  sys((3, 1), role.engine, "\u{F0C4}", "docproc",
    fn: "takes files apart", ref: <proc>, w: W, size: S),

  sys((1.5, 2), role.engine, "\u{F0E8}", "go-ai",
    fn: "one model client for every Torii role", ref: <ai>, w: 2 * W, size: S),
  sys((3, 2), palette.ink-muted, "\u{F120}", "System tools",
    fn: "ffmpeg, LibreOffice…", ref: <tools>, w: W, size: S),

  scope-header((1.5, 2.75), "Platform libraries · used by both services", ref: <ph>, size: S),
  node((1.5, 3.3), name: <plat>,
    block(width: 4 * W + 3 * G + 150pt * S,
      grid(columns: (1fr,) * 6, column-gutter: 8pt * S,
        cell("go-core", [lifecycle \ events]),
        cell("go-web-sdk", [service \ upload]),
        cell("go-messaging", [outbox \ queues]),
        cell("go-database", [pool \ migrations]),
        cell("go-storage", [object \ store]),
        cell("sqlate", [SQL \ statements]))),
    shape: "rect", fill: none, stroke: none, inset: 0pt),
  scope((<ph>, <plat>), accent: role.std),

  flow(<mik>, <web>, stroke: e-aux, size: S),
  flow(<mik>, <loop>, stroke: e-aux, size: S),
  flow(<bun>, <inf>, stroke: e-aux, size: S),
  flow(<bun>, <proc>, stroke: e-aux, size: S),
  flow(<loop>, <ai>, stroke: e-aux, size: S),
  flow(<inf>, <ai>, stroke: e-aux, size: S),
  flow(<proc>, <tools>, stroke: e-aux, size: S),
)
