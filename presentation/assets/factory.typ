// factory: one task through the agentic workflow, each stage marked with the lesson it applies.
// The architect approves the brief; an implementer builds each slice on quoted standards; two
// reviewers run apart; an editor keeps the notes true; the architect accepts; and a retro turns a
// mistake into a design change or a check.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let W = 195pt * S
#diagram(
  spacing: (2.4 * tokens.space-between-shapes, 1.6 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.client, "\u{F007}", "Architect",
    fn: "approves the brief",
    body: [two touches per task, \ not seven stops], ref: <in>, w: W, size: S),
  sys((1, 0), role.engine, "\u{F121}", "Implementer",
    fn: "one slice at a time",
    body: [loads the standards quoted, \ not whole], ref: <impl>, w: W, size: S),
  sys((2, 0), role.std, "\u{F0E3}", "Two reviews, apart",
    fn: "separate contexts",
    body: [standards: is it built well? \ spec: is it the right thing?], ref: <rev>, w: W, size: S),

  sys((2, 1), role.engine, "\u{F040}", "Editor",
    fn: "keeps the notes current",
    body: [notes state only what \ is true now], ref: <ed>, w: W, size: S),
  sys((1, 1), role.client, "\u{F007}", "Architect",
    fn: "accepts the result",
    body: [the second touch], ref: <out>, w: W, size: S),
  sys((0, 1), role.cloud, "\u{F021}", "Retro",
    fn: "a mistake, then a fix",
    body: [a design change first, \ then a check], ref: <retro>, w: W, size: S),

  sys((0, 2), role.infra, "\u{F00C}", "Checks, not prose",
    fn: "a check names its own fix",
    body: [a rule an agent kept \ breaking became a check], ref: <chk>, w: W, size: S),

  flow(<in>, <impl>, size: S),
  flow(<impl>, <rev>, size: S),
  flow(<rev>, <ed>, size: S),
  flow(<ed>, <out>, size: S),
  flow(<out>, <retro>, stroke: e-fb, size: S),
  flow(<retro>, <chk>, stroke: e-fb, size: S),
)
