# The presentation's starting structure

The `.showcase` `presentation` task starts from the
[capstone progress page](https://claude.ai/artifact/Sn4MG7bakjZJu7wYKtUnV1), an illustrated tour
of the capstone as it stood on 30 November 2026. The page walks the signal flow from the browser
down to the libraries, one section per layer, and its order is the deck's starting skeleton. This
note records what the deck takes from the page, what it redraws, and what it adds.

## What the deck takes

- **The order.** The page's sections, top to bottom: the system overview, the browser client,
  data contexts, the context-bound chat agent and its sub-agents, hybrid search, ingest between
  Mikoshi and Bunrei, a Bunrei job and its profile, the event protocol and its lineage, the
  chunk contract, and the libraries. Each section becomes one or two slides, with the live run
  through Mikoshi between them where a layer has something to show.
- **The claims.** Each section opens with a short lede and each figure has a caption that says
  what to notice. Both are written as one claim each, which fits presenterm's sparse slides.
- **The facts.** The page's figures name the real values: the demo dataset's tree, `standard@v1`'s
  per-stage settings, the job states, the event envelope, the stack's ports, and the library
  releases the capstone drove. They were checked against the three repositories and
  `~/architecture` when the page was written.

## What the deck redraws

The page's figures are hand-written SVG in an SV-2 style. The deck's diagrams are Typst and
Fletcher sources rendered to images, built from `~/tau/diagrams/ingredients` and laid out as
`~/presentations/open-inference-stack`, whose `assets/design/sv2.typ` already holds the SV-2
helpers. Each page figure is the specification for its redraw: its boxes, edges, labels, and
encoding (calls over HTTP, events on JetStream, work in progress), not an asset to export.

## What the deck adds

The page describes the architecture. The task also asks for an argument and a demonstration:

- **The merits of an elemental architecture.** The page's libraries section lists what the
  capstone built into go-messaging, go-core, go-web-sdk, go-ai, web-app-sdk, docproc, docinfer,
  and the Torii gateway. The deck states the argument that evidence supports: each missing
  capability went into a reusable library, not into a service, and each layer can be replaced
  without touching the layers above it.
- **Each layer's expansion points.** Live sources (srt, rtmp, http, and udp, read as they arrive),
  external connectors into the context model, the fold-scrubber, replay to a new consumer, the
  artifact system, and the graduations. The page names none of them.
- **The live run's beats.** The demo dataset's live steps ([dataset](dataset.md)) belong with the
  data contexts slides, and the recovery scenario `acceptance` scripts (a Bunrei replica killed
  mid-job) belongs with ingest and processing.
- **What exists at `demo-load`.** The deck presents what is built when `demo-load` runs. The page
  marks Mikoshi's client views as in progress or planned (`items-client`, `chat-client`,
  `signal-flow`, among others); a slide whose view isn't built by then shows a diagram in place
  of the live view.

## What the live run depends on

- **Ingest time.** From a clean stack (`stack:reset`, then `dataset:live`), the load's ingest
  finishes in about 15 minutes; one measured run took 892 seconds.
- **The live files' ingest.** Mikoshi keeps a deleted item's ingest record for up to 24 hours,
  until its orphan reclaimer runs. Within a day of a rehearsal, a live file added in the client
  reads `completed` at once and shows no ingest. Only `stack:reset` brings back a visible live
  ingest.
- **The tour's scan.** `old_scans-70` is a page of an 1890s moral-reform journal, which a broad
  live search may surface.
- **The leaflets' OCR.** The Korea leaflet ingests as a description of its scene, with no OCR
  text. The Iraq leaflet is the strong OCR example.
- **Ghosts in the Machine's transcript.** Its end carries Bunrei's transcription prompt, which a
  search hit or chat citation from the video can show, until Bunrei's backlog fixes it.

## Keeping the page

The page's HTML is published at the link above and isn't kept in this repository. When the deck's
structure settles, this note's sections give way to the deck in `presentation/`, and the note
keeps only what the deck doesn't say.
