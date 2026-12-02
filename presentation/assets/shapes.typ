// shapes: two shapes of one capability. In the monolith, the server and its separate ingest process
// share one codebase's internal packages and carry their own model settings; in the elemental shape,
// each concern sits at its own layer: services with their own data, libraries released by tag, and
// one gateway for every model.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let H = 150pt * S
#let W = 225pt * S
#let G = 0.8 * tokens.space-between-shapes
#diagram(
  spacing: (G, 1.0 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((0.5, 0), "A monolith", sub: "one codebase, one release", ref: <mh>, size: S),
  sys((0, 1), role.client, "\u{F233}", "Server",
    fn: "API · chat · search", ref: <srv>, w: H, size: S),
  sys((1, 1), role.client, "\u{F1B3}", "Ingest process",
    fn: "scales on its own", ref: <ing>, w: H, size: S),
  sys((0.5, 2), palette.ink-muted, "\u{F085}", "Shared internal packages",
    fn: "model adapters · storage · events · retrieval",
    body: [built for this one application: \
      can't be released or reused on their own], ref: <pkg>, w: 2 * H + G, size: S),
  sys((0.5, 3), palette.ink-muted, "\u{F2DB}", "Model settings in each process",
    fn: "model serving inside the application's stack", ref: <mset>, w: 2 * H + G, size: S),
  scope((<mh>, <srv>, <ing>, <pkg>, <mset>), accent: role.client),

  node((2, 2), stack(dir: ttb, spacing: 8pt * S,
      text(size: 2 * tokens.size-title * S, fill: role.cloud, "\u{F061}"),
      ilabel([adopt, \ layer by layer], fill: role.cloud, size: S)),
    fill: none, stroke: none),

  scope-header((3, 0), "Elemental", sub: "each concern at its own layer", ref: <eh>, size: S),
  sys((3, 1), role.std, "\u{F1C0}", "Services",
    fn: "one concern each, each its own data",
    body: [used only through their APIs and events], ref: <svc>, w: W, size: S),
  sys((3, 2), role.engine, "\u{F02D}", "Libraries",
    fn: "released by tag",
    body: [any service or application can use them], ref: <lib>, w: W, size: S),
  sys((3, 3), role.gateway, "\u{F0E8}", "Torii",
    fn: "one routing point for every model",
    body: [local hosts first, the cloud for overflow], ref: <gw>, w: W, size: S),
  scope((<eh>, <svc>, <lib>, <gw>), accent: role.std),

  edge(<srv>, <pkg>, "-|>", stroke: e-aux),
  edge(<ing>, <pkg>, "-|>", stroke: e-aux),
  edge(<svc>, <lib>, "-|>", stroke: e-aux),
  edge(<lib>, <gw>, "-|>", stroke: e-aux),
)
