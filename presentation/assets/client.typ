// client: the web client's stack. The workbench's client is composed from four in-house packages
// straight on the browser's own standards rather than a framework; Lit, the one third-party
// runtime library, is a dependency of Components and the client alone.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let PW = 140pt * S
#diagram(
  spacing: (0.9 * tokens.space-between-shapes, 2.4 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((1.5, 0), role.client, "\u{F0AC}", "The workbench's web client",
    fn: "served by the workbench itself · the address selects the context",
    body: [context tree · items · upload · item view · search · chat],
    ref: <app>, w: 400pt * S, size: S),

  sys((0, 1), role.std, "\u{F0E8}", "App SDK",
    fn: "the application's plumbing",
    body: [router · API client \ events · upload], ref: <sdk>, w: PW, size: S),
  sys((1, 1), role.std, "\u{F12E}", "Components",
    fn: "built on Lit",
    body: [drawer · chat thread \ lists · dialogs], ref: <cmp>, w: PW, size: S),
  sys((2, 1), role.std, "\u{F1FC}", "Foundation",
    fn: "plain CSS and modules",
    body: [tokens · page layout \ scroll regions], ref: <fnd>, w: PW, size: S),
  sys((3, 1), role.std, "\u{F03E}", "Icons",
    fn: "one module per icon",
    body: [a bundle carries \ only what it imports], ref: <ico>, w: PW, size: S),
  scope((<sdk>, <cmp>, <fnd>, <ico>), ref: <pkgs>, accent: role.std),

  sys((1, 2), palette.ink-muted, "\u{F121}", "Lit 3",
    fn: "used by Components and the client",
    body: [the one third-party \ runtime library],
    ref: <lit>, w: 200pt * S, size: S),

  sys((1.5, 3), role.engine, "\u{F0E3}", "The browser's own standards",
    fn: "web components · CSS · JavaScript modules · fetch",
    body: [no framework to follow, so nothing to migrate when frameworks churn],
    ref: <plat>, w: 400pt * S, size: S),

  flow(<app>, <pkgs>, stroke: e-aux, label: "four in-house packages, each pinned to a released version", size: S),
  flow(<pkgs>, <plat>, stroke: e-aux, size: S),
  edge(<cmp>, <lit>, "-|>", stroke: e-aux),
  edge(<lit>, <plat>, "-|>", stroke: e-aux, corner: "|-"),
)
