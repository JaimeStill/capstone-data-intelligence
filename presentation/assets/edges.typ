// edges: the layers as the edges of an agent's work, on a generic layered architecture. The
// agent's context is pinpointed at one library in the middle of the stack; it traverses up to
// what that library builds on and down to what builds on it only as a design or a fix needs,
// never holding the whole architecture at once.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let BW = 120pt * S
#let BH = 34pt * S
#let dim = palette.ink-subtle
#let reach = (paint: role.cloud, thickness: tokens.stroke-thin * 1.4, dash: "dashed")
#let cell(pos, name, ref: none, focus: false, near: false) = node(pos,
  text(size: tokens.size-label * S, fill: if focus or near { palette.ink } else { dim }, name),
  width: BW, height: BH, shape: "rect", name: ref,
  fill: if focus { palette.surface } else { none },
  stroke: if focus { tokens.stroke-emphasis * 1.6 + role.cloud } else if near { reach } else { tokens.stroke-thin + dim },
  corner-radius: tokens.radius-shape)
#let layer(y, name) = node((-1, y), align(right, text(size: tokens.size-label * S,
  weight: tokens.weight-bold, fill: palette.ink-muted, upper(name))), stroke: none, width: 150pt * S)
#let lbl(body, ..args) = (label: ilabel(body, fill: role.cloud, size: S), label-fill: palette.surface,
  label-sep: tokens.label-sep, ..args.named())
#diagram(
  spacing: (0.8 * tokens.space-between-shapes, 1.5 * tokens.space-between-shapes),
  mark-scale: 130%,

  layer(0, "Principles"),
  cell((0, 0), "principle"), cell((1, 0), "standard"), cell((2, 0), "principle"),
  cell((3, 0), "standard", ref: <p>, near: true), cell((4, 0), "principle"),
  layer(1, "Core SDKs"),
  cell((0.5, 1), "core"), cell((2, 1), "client SDK"), cell((3, 1), "web service", ref: <c>, near: true),
  layer(2, "Infrastructure"),
  cell((0, 2), "database"), cell((1, 2), "storage"), cell((2, 2), "SQL"),
  cell((3, 2), "messaging", ref: <i>, near: true), cell((4, 2), "web packages"),
  layer(3, "Capabilities"),
  cell((0, 3), "model client"), cell((1, 3), "extraction"), cell((2, 3), "components"),
  cell((3, 3), "model stages", ref: <focus>, focus: true),
  layer(4, "Services"),
  cell((0.5, 4), "service"), cell((2, 4), "service"), cell((3, 4), "service", ref: <s>, near: true),
  layer(5, "Clients"),
  cell((1, 5), "web client"), cell((3, 5), "web client", ref: <w>, near: true),

  node((4.75, 3), align(left, stack(dir: ttb, spacing: 5pt * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.cloud, "An agent's context"),
      text(size: tokens.size-label * S, fill: palette.ink-muted, style: "italic", "one library, one task"),
      text(size: tokens.size-caption * S, fill: palette.ink, [not the whole architecture]))),
    stroke: none, width: 200pt * S, name: <note>),
  edge(<note>, <focus>, "-|>", stroke: tokens.stroke-emphasis + role.cloud),

  edge(<focus>, <i>, "-|>", stroke: e-fb, ..lbl("up: what it builds on", label-side: left)),
  edge(<i>, <c>, "-|>", stroke: reach),
  edge(<c>, <p>, "-|>", stroke: reach),
  edge(<focus>, <s>, "-|>", stroke: e-fb, ..lbl("down: what builds on it", label-side: left)),
  edge(<s>, <w>, "-|>", stroke: reach),
)
