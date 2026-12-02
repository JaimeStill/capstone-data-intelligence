// groundwork: the 150 days before the capstone, in six phases: the workflow, the first libraries
// and principles, the first spike to graduate, the software-factory redesign, the research wave,
// and the graduation wave; then the capstone repositories built on them.
#import "design/sv2.typ": *
#set page(width: auto, height: auto, margin: tokens.pad-inside-container, fill: palette.surface)
#set text(font: tokens.font, fill: palette.ink)

#let S = 1.5
#let W = 165pt * S
#diagram(
  spacing: (1.5 * tokens.space-between-shapes, 1.5 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((1, -0.65), "150 days of groundwork · 30 Jun to 26 Nov", ref: <gh>, size: S),

  sys((0, 0), role.gateway, "\u{F0AD}", "The workflow",
    fn: "from 30 Jun",
    body: [an agent workflow, \ released as it grew], ref: <wf>, w: W, size: S),
  sys((1, 0), role.std, "\u{F0E3}", "Libraries, principles",
    fn: "from 19 Aug",
    body: [the first libraries, \ then the architecture], ref: <lib>, w: W, size: S),
  sys((2, 0), role.engine, "\u{F0C3}", "The first spike",
    fn: "2 to 4 Sep",
    body: [a question answered, \ then a library], ref: <spike>, w: W, size: S),

  sys((0, 1), role.gateway, "\u{F013}", "A software factory",
    fn: "1 to 5 Oct",
    body: [the workflow redesigned: \ two touches per task], ref: <fac>, w: W, size: S),
  sys((1, 1), role.engine, "\u{F0C3}", "The research wave",
    fn: "9 Oct to 21 Nov",
    body: [31 of 37 spikes: \ models, AI, the web], ref: <wave>, w: W, size: S),
  sys((2, 1), role.std, "\u{F0E3}", "The graduation wave",
    fn: "12 to 26 Nov",
    body: [go-ai, docproc, docinfer, \ the web stack, ai-hosting], ref: <grad>, w: W, size: S),

  scope((<gh>, <wf>, <lib>, <spike>, <fac>, <wave>, <grad>), accent: role.std),

  sys((3.35, 0.5), role.client, "\u{F1B3}", "The capstone",
    fn: "from 27 Nov",
    body: [three repositories, \ built on all of it], ref: <cap>, w: W, size: S),

  flow(<wf>, <lib>, size: S),
  flow(<lib>, <spike>, size: S),
  flow(<fac>, <wave>, size: S),
  flow(<wave>, <grad>, size: S),
  edge(<spike>, <fac>, "-|>", stroke: e-req, corner: "|-|"),
  flow(<grad>, <cap>, size: S),
)
