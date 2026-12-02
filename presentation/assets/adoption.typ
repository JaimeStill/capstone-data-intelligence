// adoption: a stepwise path by which Athena takes up the elemental layers, each step shipping and
// reversible on its own: models, the embedding space, ingest, the model client, agentic chat, and
// infrastructure over time. Beneath it, what stays Athena's.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let W = 200pt * S
#let G = 1.4 * tokens.space-between-shapes
#let step(pos, n, accent, glyph, title, fn, body, ref) = sys(pos, accent, glyph, [#n · #title],
  fn: fn, body: body, ref: ref, w: W, size: S)

#diagram(
  spacing: (G, 1.3 * tokens.space-between-shapes),
  mark-scale: 130%,

  step((0, 0), 1, role.gateway, "\u{F0E8}", "Models", "two keys on Torii",
    [chat interactive, ingest bulk: \ no code change], <s1>),
  step((1, 0), 2, role.engine, "\u{F0EC}", "Embeddings", "a new space, built beside",
    [the current space serves \ until the new one is ready], <s2>),
  step((2, 0), 3, role.engine, "\u{F0C5}", "Ingest", "Athena as a Bunrei consumer",
    [Athena keeps its own data \ and its own tables], <s3>),
  step((0, 1), 4, role.engine, "\u{F0AD}", "Model client", "go-ai behind its interfaces",
    [the vendor adapters reduce \ to one client], <s4>),
  step((1, 1), 5, role.cloud, "\u{F086}", "Agentic chat", "a new surface",
    [beside today's chat \ until it reaches parity], <s5>),
  step((2, 1), 6, role.std, "\u{F02D}", "Infrastructure", "a package as each is touched",
    [the web client last: \ the largest step], <s6>),

  flow(<s1>, <s2>, size: S),
  flow(<s2>, <s3>, size: S),
  edge(<s3>, (2, 0.5), (0, 0.5), <s4>, "-|>", stroke: e-req),
  flow(<s4>, <s5>, size: S),
  flow(<s5>, <s6>, size: S),

  node((1, 2), name: <stay>, block(width: W, align(left, stack(dir: ttb, spacing: 6pt * S,
      text(size: tokens.size-title * S, weight: tokens.weight-bold, fill: role.infra, "\u{F023}  Stays Athena's"),
      block(spacing: 0pt, line(length: 100%, stroke: tokens.stroke-thin + palette.border)),
      text(size: tokens.size-caption * S, fill: palette.ink,
        [• its strategy \
         • auth and authorization: \ #h(1em) out of the capstone by design \
         • its document product \ #h(1em) and domain features \
         • its own data])))),
    shape: "rect", fill: none, stroke: (paint: role.infra, thickness: tokens.stroke-emphasis, dash: "dashed"),
    inset: tokens.pad-inside-shape * S, corner-radius: tokens.radius-shape),
)
