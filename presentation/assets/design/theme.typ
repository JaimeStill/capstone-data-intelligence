// theme: the terminal-native palette, kanagawa: surfaces, ink, borders, and single-value accents,
// with the canvas the deck's own dark background.
// From open-inference-stack (bfeb46c), unlicensed (the architect's own repository): comments cut to this header.

#import "tokens.typ": tokens

#let palette = (
  surface:        rgb("#1f1f28"),
  surface-muted:  rgb("#2a2a37"),
  surface-raised: rgb("#16161d"),

  ink:            rgb("#dcd7ba"),
  ink-muted:      rgb("#c8c093"),
  ink-subtle:     rgb("#727169"),

  border:         rgb("#54546d"),
  border-muted:   rgb("#363646"),

  violet:  rgb("#957fb8"),
  cyan:    rgb("#7aa89f"),
  blue:    rgb("#7e9cd8"),
  yellow:  rgb("#e6c384"),
  red:     rgb("#c34043"),
  green:   rgb("#98bb6c"),
  orange:  rgb("#ffa066"),
)
