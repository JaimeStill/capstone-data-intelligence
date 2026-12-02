// thesis: the talk's argument as a flow, from a standard at the level of greatest impact, to
// capabilities that interoperate against it, to the agentic software factory they found, each
// with what the capstone shows of it.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.6
#let W = 200pt * S
#diagram(
  spacing: (4.2 * tokens.space-between-shapes, tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.std, "\u{F0E3}", "Standardize",
    fn: "at the level with the greatest impact",
    body: [• principles for every repo \
      • contracts both sides build to \
      • one gateway for every model],
    ref: <std>, w: W, size: S),
  sys((1, 0), role.client, "\u{F1E6}", "Interoperate",
    fn: "built against the standards",
    body: [• a library per concern \
      • thin services composed of them \
      • a web-native client],
    ref: <cap>, w: W, size: S),
  sys((2, 0), role.gateway, "\u{F0AD}", "Software factory",
    fn: "agentic, on that foundation",
    body: [• small layers, clear edges \
      • an agent works in one layer \
      • a fix lands where it belongs],
    ref: <fac>, w: W, size: S),

  flow(<std>, <cap>, label: "enables", size: S),
  flow(<cap>, <fac>, label: "founds", size: S),
)
