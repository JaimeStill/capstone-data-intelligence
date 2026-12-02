// thesis: the strategy as a staircase, from standards at the level of greatest impact, to
// capabilities that interoperate against them, to the agentic software factory they build.
#import "design/sv2.typ": *
#show: canvas

#let S = 2.0
#let W = 250pt * S
#let step(a, b, label) = edge(a, b, "-|>", corner: "-|",
  stroke: e-req,
  label: ilabel(label, fill: palette.ink-muted, size: S),
  label-side: right, label-pos: 0.3,
  label-fill: palette.surface, label-sep: tokens.label-sep)
#diagram(
  spacing: (1.1 * tokens.space-between-shapes, 1.6 * tokens.space-between-shapes),
  mark-scale: 160%,

  sys((0, 2), role.std, "\u{F0E3}", "Standardize",
    fn: "at the level with the greatest impact",
    body: [• principles that hold everywhere \
      • contracts every side builds to \
      • one interface to each shared resource],
    ref: <std>, w: W, size: S),
  sys((1, 1), role.client, "\u{F1E6}", "Interoperate",
    fn: "capabilities built against the standards",
    body: [• one component per concern \
      • capabilities composed of components \
      • only contracts cross a boundary],
    ref: <cap>, w: W, size: S),
  sys((2, 0), role.gateway, "\u{F0AD}", "Agentic software factory",
    fn: "on that foundation",
    body: [• small units, clear edges \
      • an agent works within one edge \
      • a change lands where it belongs],
    ref: <fac>, w: W, size: S),

  step(<std>, <cap>, "enables"),
  step(<cap>, <fac>, "builds"),
)
