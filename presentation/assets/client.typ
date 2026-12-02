// client: the web client's stack. Mikoshi's client is composed from four standards-lab packages,
// with Lit as the one third-party runtime library, straight on the browser's own standards: no
// framework ecosystem and no virtual DOM.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let PW = 128pt * S
#diagram(
  spacing: (0.9 * tokens.space-between-shapes, 2.0 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((1.5, 0), role.client, "\u{F0AC}", "Mikoshi web client",
    fn: "served from Mikoshi's own binary · the URL selects the context",
    body: [context tree · items · upload · item view · search · chat],
    ref: <app>, w: 400pt * S, size: S),

  sys((0, 1), role.std, "\u{F0E8}", "web-app-sdk",
    fn: "the application runtime",
    body: [router · API client \ events · upload], ref: <sdk>, w: PW, size: S),
  sys((1, 1), role.std, "\u{F12E}", "web-components",
    fn: "Lit elements",
    body: [drawer · chat thread \ lists · dialogs], ref: <cmp>, w: PW, size: S),
  sys((2, 1), role.std, "\u{F1FC}", "web-foundation",
    fn: "plain CSS and modules",
    body: [tokens · page layout \ scroll regions], ref: <fnd>, w: PW, size: S),
  sys((3, 1), role.std, "\u{F03E}", "web-icons",
    fn: "one module per icon",
    body: [a bundle carries \ only what it imports], ref: <ico>, w: PW, size: S),
  scope((<sdk>, <cmp>, <fnd>, <ico>), ref: <pkgs>, accent: role.std),

  sys((1.5, 2), palette.ink-muted, "\u{F121}", "Lit 3",
    fn: "the one third-party runtime library the client declares",
    body: [a thin base class for standard web components],
    ref: <lit>, w: 400pt * S, size: S),

  sys((1.5, 3), role.engine, "\u{F0AC}", "The browser's own standards",
    fn: "custom elements · shadow DOM · CSS · ES modules · fetch",
    body: [no framework ecosystem · no virtual DOM: components render real DOM],
    ref: <plat>, w: 400pt * S, size: S),

  flow(<app>, <pkgs>, stroke: e-aux, label: "four @standards-lab packages, each pinned to a git tag", size: S),
  flow(<pkgs>, <lit>, stroke: e-aux, size: S),
  flow(<lit>, <plat>, stroke: e-aux, size: S),
)
