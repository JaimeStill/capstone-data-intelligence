// groundwork: the 150 days of foundation before the deconstructed system, in six phases: the
// workflow, the principles and first libraries, the first spike, the software factory, the
// research wave, and the graduation wave; then the three repositories built atop them.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 275pt * S
#diagram(
  spacing: (1.8 * tokens.space-between-shapes, 3.8 * tokens.space-between-shapes),
  mark-scale: 130%,

  scope-header((1, -0.65), "150 days of foundation · 30 Jun to 26 Nov", ref: <gh>, size: S),

  sys((0, 0), role.gateway, "\u{F0AD}", "The workflow",
    fn: "from 30 Jun",
    body: [agentic software workflow, \ continuously improved (kaizen)], ref: <wf>, w: W, size: S),
  sys((1, 0), role.std, "\u{F0E3}", "Libraries, principles",
    fn: "from 19 Aug",
    body: [architecture principles and initial \ libraries, hand-crafted from experience], ref: <lib>, w: W, size: S),
  sys((2, 0), role.engine, "\u{F0C3}", "The first spike",
    fn: "2 to 4 Sep",
    body: [experiment in isolation to \ refine an idea into a standard], ref: <spike>, w: W, size: S),

  sys((0, 1), role.gateway, "\u{F013}", "A software factory",
    fn: "1 to 5 Oct",
    body: [the agent proved it could build on its own; \ the process turned to rigorous planning and \ results-based verification over code review], ref: <fac>, w: W, size: S),
  sys((1, 1), role.engine, "\u{F0C3}", "The research wave",
    fn: "9 Oct to 21 Nov",
    body: [31 of 37 spikes: \ models, AI, the web], ref: <wave>, w: W, size: S),
  sys((2, 1), role.std, "\u{F0E3}", "The graduation wave",
    fn: "12 to 26 Nov",
    body: [model client · processing \ web stack · gateway], ref: <grad>, w: W, size: S),

  scope((<gh>, <wf>, <lib>, <spike>, <fac>, <wave>, <grad>), accent: role.std),

  sys((2, 2), role.client, "\u{F1B3}", "Deconstructed system",
    fn: "from 27 Nov",
    body: [three repositories, \ built atop this foundation], ref: <cap>, w: W, size: S),

  flow(<wf>, <lib>, size: S),
  flow(<lib>, <spike>, size: S),
  flow(<fac>, <wave>, size: S),
  flow(<wave>, <grad>, size: S),
  edge(<spike>, <fac>, "-|>", stroke: e-req, corner: "|-|"),
  flow(<grad>, <cap>, size: S),
)
