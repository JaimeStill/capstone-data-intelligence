// thesis: the strategy as a staircase, from standards at the level of greatest impact, to
// capabilities that interoperate against them, to the agentic software factory they build.
#import "design/sv2.typ": *
#show: canvas

#let S = 2.0
#let W = 300pt * S
#let step(a, b, label) = edge(a, b, "-|>", corner: "|-",
  stroke: e-req,
  label: ilabel(label, fill: palette.ink-muted, size: S),
  label-side: left, label-pos: 0.35,
  label-fill: palette.surface, label-sep: tokens.label-sep)
#diagram(
  spacing: (-0.32 * W, 2.2 * tokens.space-between-shapes),
  mark-scale: 160%,

  sys((0, 2), role.std, "\u{F0E3}", "Standardize",
    fn: "at the level with the greatest impact",
    body: [• clearly defined principles and references \
      • layered infrastructure on open standards \
      • segregated dependencies, easy to replace],
    ref: <std>, w: W, size: S),
  sys((1, 1), role.client, "\u{F1E6}", "Interoperate",
    fn: "each layer owns one cohesive purpose",
    body: [• internal state and operations, kept inside \
      • a public interface is the only contract \
      • the same at every scale: library, service, system],
    ref: <cap>, w: W, size: S),
  sys((2, 0), role.gateway, "\u{F0AD}", "Agentic software factory",
    fn: "scoped around this foundation",
    body: [• one boundary, one focused context \
      • start at a layer, traverse as needed \
      • clear signal flow to triage and evolve],
    ref: <fac>, w: W, size: S),

  step(<std>, <cap>, "enables"),
  step(<cap>, <fac>, "builds"),
)
