# goal · capstone.data-intelligence.showcase

- **State:** idle
- **Task:** none
- **Branch:** none

## Tasks

1. [x] bunrei-notes
2. [x] event-sequence-notes
3. [x] bunrei-service
4. [x] bunrei-image
5. [x] mikoshi-image
6. [x] demo-load
7. [x] ingest-fixes
8. [x] presentation
9. [ ] mikoshi-service
10. [ ] demonstrations
11. [ ] acceptance

## Task brief · presentation

**Problem**

Leadership expects the case for taking Athena apart into an elemental architecture. The talk has to
show why standardizing each layer, and building against those standards, lays the foundation for an
agentic software factory, how Athena can adopt it, and where the architecture leads beyond that.
The capstone and its services are illustrations, not products, and the audience doesn't know them.
The architect's review of the first build set the deck's framing; the research is committed.

**Behaviors**
1. A presenterm deck titled "Elemental Architecture", subtitled "How standardized layers build an
   agentic software factory". Its parts, in order: Orientation, Anatomy of an Elemental System,
   Agentic Software Factory, an unnumbered Demonstrations divider, a closing slide on where Elemental
   Architecture leads, and Questions. The deck holds 20 slides, and the talk fits 30–40 minutes
   with the demonstrations. Distinct mise tasks: `render` draws the figures; `present` shows the
   deck; `export` exports it. Neither `present` nor `export` renders. The deck has no speaker notes;
   `presentation/sources.md` keeps each claim's source.
2. **Orientation** frames the talk as a tech demo and states the thesis: standardize at the level
   with the greatest impact; build capabilities that interoperate against those standards; this is
   the foundation of an agentic software factory. It says auth is out of scope.
3. **Anatomy of an Elemental System** tours the system top-down in 5 slides: The system, with the
   shared libraries as its lower layer; Queries, commands, and events; The client; The model
   gateway; The chat agent. Each slide makes one claim, answering what standard the layer is built
   against and what that buys, with one figure. It shows:
   - each service owning its data, with only calls and events crossing between them;
   - the web-native client, with no framework ecosystem;
   - the gateway, built on agentgateway, as one keyed endpoint with priority and cloud overflow,
     with multi-host balancing as a feature waiting on hardware;
   - the agent loop, built into the workbench and slated to promote into go-ai.
4. **Agentic Software Factory** opens on its divider, slide 11, and holds slides 12–17, in order:
   - The foundation was laid first;
   - Spikes graduate into libraries and standards;
   - The factory emerged over time: from an agent assisting a developer to planned and verified
     work, the method planned back from the goal;
   - Layers are the edges of an agent's work: an agent starts in one focused context and moves up
     and down the layers only as far as the work needs;
   - Fix the cause, not the symptom: one task, six repositories, two hours;
   - Carve out what every service needs: document processing and model access as shared layers,
     with Athena keeping its own service boundary, largely as it is.
5. (Removed in review: the Athena transition part. The architect: its slides were off topic or
   added too little beyond what the earlier slides already form.)
6. **Where Elemental Architecture Leads** follows the demonstrations as one slide with one figure,
   a vision rather than a claim of work done. The figure draws one organization's data platform
   spanning headquarters at home and elements forward across the globe in DDIL (denied,
   disrupted, intermittent, limited) conditions, with Identity Management at its centre, Athena as
   the organization's contextual memory, one signal traced from a forward sensor to Athena, and
   federation with other organizational data platforms. The line "Libraries interconnect to build
   systems; systems interconnect to build organizations." sits above it, and the caption "Owned,
   not licensed: the cost to operate it, and the people to run it." below.
7. Slides and figures use role names: the model gateway, the document processor, the workbench.
   No codename appears on a slide or figure. `presentation/sources.md` maps the codenames, for Q&A.
8. No slide, figure, or source entry cites Athena's file paths, internal metrics, contributor
   figures, or security internals. The talk isn't a competition with Athena. Technical detail stays at the
   level of patterns.
9. Every figure is a Typst and Fletcher diagram on the deck's copy of the SV-2 design. Where the
   progress page has a figure, it is the spec for the redraw.
10. Every number and dated claim traces to the research dossiers, the local Athena dossier, or the
    repositories, and no claim goes past its evidence.
11. The root's mise pins presenterm, typst and resvg, and the check passes.
12. A note records the presentation standards drawn from open-inference-stack and this review:
    framing, structure, figures, layout, tooling, and process. A pending edit proposes it to the
    architecture layer.

**Test seams**
- `mise run render`: every diagram compiles and renders.
- `mise run export`: presenterm's export parses every slide.
- A PDF export, read by eye: nothing overflows.
- `mise run check`.

**Slices**
1–5. Done: the tools and the skeleton; Orientation and Elemental Architecture; Agentic Software
   Factory; Monolithic vs Elemental; the closing, speaker notes, and the Athena pass.
6. Role names across the slides, the figures and the notes; Part 2's claims reshaped to standard
   and payoff; the plants in Parts 1–3.
7. Part 4 narrowed to Athena; Part 5 with its figures; the closing folded into Part 5; the
   Demonstrations divider unnumbered.
8. The presentation standards note and its pending edit.

The architect's slide-by-slide review then continues, with each agreed change committed on the
branch. The review supersedes what slices 1–7 say about speaker notes, Part 4, and Part 5.

**Out of scope**

The live demonstrations, the Mikoshi image, the analysis scenarios, the rehearsal captures, and the
full rehearsal, all of which belong to `demonstrations`; auth; building identity and
classification platforms, which the closing slide draws only as a vision; compose changes; any
release.

**Door**

Two-way: the work is files in the root, and nothing is released.

## Decisions

- event-sequence-notes: web-app-sdk's docs are linked at the commit its release tag was built
  from (`2e26e68` for v0.3.0), since release tags hold no `docs/`; the pin moves with the tag.
  Rejected: `main`, which can describe a contract the pinned `sseSequence` doesn't speak.
- mikoshi-image: the stack's Mikoshi has no interactive-class key until `mikoshi-service`, since
  `hosting key issue` writes only `AI_GATEWAY_TOKEN`.
- mikoshi-image: Mikoshi's image releases only when a `.showcase` task needs a newer one, and that
  task's brief plans it; `.mikoshi` briefs carry no image Release line.
- ingest-fixes: `.mikoshi` `upload-types` adopts this task's releases: go-web-sdk v0.21.0, and
  an untyped item's `media_type` refined from `application/octet-stream` with docproc's
  `route.MediaType`, as the root's uploader types its files. This session sends `.mikoshi`'s
  agent the details at SHIP. Rejected: gabriel-vasile/mimetype, a second detector that can
  disagree with Bunrei's routing; web-app-sdk sending `application/octet-stream`.
- ingest-fixes: the root stack keeps Mikoshi `image/v0.1.0`, since the demo's live files, `.ogg`
  and `.docx`, are typed by browsers.
- presentation: the deck's figures are Typst on fletcher 0.6.0, which names node shapes by string
  and accepts only `"-|"`, `"|-"`, `"-|-"`, and `"|-|"` as an edge's `corner`. `currency` doesn't
  scan Typst package pins, so fletcher's pin is checked by hand.
- presentation: `present` runs presenterm without `-x`; `demonstrations` adds it for its `+exec`
  snippet. `export` passes `presentation/export.yaml`'s fixed grid, since presenterm's export
  fails without a terminal.
- presentation: presenterm 0.16.1's `--validate-overflows` doesn't fire in export mode, so a slide
  is checked for overflow by eye on a PDF export.
- presentation: figures render 3840 px wide and the slide margin is 4%, since presenterm's default
  8% margin, not the PNG's width, limited a figure's size.
- presentation: the deck names services by role, never codename: the model gateway, the document
  processor, the workbench; `presentation/sources.md` maps them for Q&A. `demonstrations` follows it.
- presentation: the Demonstrations divider is unnumbered and follows Part 3; one closing slide,
  Where Elemental Architecture leads, follows it without a divider (the architect: one slide
  doesn't justify one), then Questions.
- presentation: in a figure, a dotted violet line is work not yet built.

## Pending edits

- coordinator · roadmap/shared-secrets-lint.toml: add capstone-bunrei, capstone-mikoshi, and
  capstone-data-intelligence to its repos, which each carry a copy of the secrets lint.
- architecture · `standards/go-elemental/principles/release-and-ci.md`, containers: an image is
  self-contained, building every artifact it embeds inside its own Dockerfile.
- coordinator · roadmap/bunrei-backlog.toml: add to its summary that docinfer keys go-ai's
  default transcription instruction in route mode too, which route mode never sends; key it in
  chat mode only, at the transcription key's next request version.
- coordinator · roadmap/typst-package-currency.toml: create a backlog goal for
  capstone-data-intelligence's `scripts/currency.sh`, which doesn't scan Typst `@preview` package
  pins, so the deck's fletcher 0.6.0 in `presentation/assets/` goes unreported; roadmap/index.toml:
  add it to `backlog`.
- architecture · `standards/presentations/README.md`: a presentations standard, from
  `context/presentations.md` in capstone-data-intelligence, that every repository's `STANDARDS.md`
  can point to. `standards/README.md` defines a standard as a technology's implementation of the
  architecture, so the index's wording or the page's home changes with it.
