// thesis: the talk's argument as a flow, from a standard at the level of greatest impact, to
// capabilities that interoperate against it, to the agentic software factory they found.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let W = 230pt
#diagram(
  spacing: (2.4 * tokens.space-between-shapes, tokens.space-between-shapes),

  sys((0, 0), role.std, "\u{F0E3}", "Standardize",
    fn: "at the level with the greatest impact", ref: <std>, w: W),
  sys((1, 0), role.client, "\u{F1E6}", "Interoperate",
    fn: "capabilities built against the standards", ref: <cap>, w: W),
  sys((2, 0), role.gateway, "\u{F0AD}", "Agentic software factory",
    fn: "the foundation they form", ref: <fac>, w: W),

  flow(<std>, <cap>, label: "enables"),
  flow(<cap>, <fac>, label: "founds"),
)
