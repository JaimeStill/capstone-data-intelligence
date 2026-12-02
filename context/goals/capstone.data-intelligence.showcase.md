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
8. [ ] presentation
9. [ ] mikoshi-service
10. [ ] demonstrations
11. [ ] acceptance

## Task brief · presentation

**Problem**

Leadership expects the case for taking Athena apart into an elemental architecture. The deck's
planned structure is a layer-by-layer tour of the capstone, written before that expectation
arrived. The talk has to show why standardizing each layer, and building against those standards,
lays the foundation for an agentic software factory, and how Athena and future capabilities can
adopt it. The capstone and Mikoshi are illustrations, not products. The research is already done
and committed.

**Behaviors**
1. A presenterm deck in the root runs from a mise task. It has Orientation, Elemental Architecture,
   Agentic Software Factory, Monolithic vs Elemental, a Demonstrations divider, and a closing, in
   that order. The four built sections hold about 20–25 slides.
2. **Orientation** frames the talk as a tech demo and states the thesis:
   - standardize at the level with the greatest impact;
   - build capabilities that interoperate against those standards;
   - this is the foundation of an agentic software factory.
3. **Elemental Architecture** tours the capstone's layers in 5–6 slides, from the system overview
   through the client, the chat agent, search, ingest and processing, and events, down to the
   libraries. Each slide makes one claim and shows one figure. The section shows:
   - the web-native client, with no framework ecosystem or virtual DOM;
   - Torii as one keyed endpoint with priority scheduling and cloud overflow, with multi-host
     balancing as a supported feature waiting on hardware;
   - the agent loop, with tools, approvals, sessions and sub-agents, as a feature graduating
     toward a library;
   - the recovery scenario as a diagram.
4. **Agentic Software Factory** shows:
   - how the groundwork came together: the spikes graduating into libraries and standards, and the
     lessons learned and applied;
   - layer boundaries giving agents natural edges for context and signal flow;
   - the capstone repositories built in under a week on that groundwork;
   - one fix carried across libraries, a service and the root in a single task.
5. **Monolithic vs Elemental** presents an adoption path for Athena, layer by layer, as
   strengthening it. Auth is named as deliberately out of scope, and leadership's four points
   emerge from the slides rather than being listed.
6. No slide or speaker note cites Athena's file paths, internal metrics, contributor figures, or
   security internals. Technical detail throughout stays at the level of patterns.
7. Every figure is a Typst and Fletcher diagram on the deck's copy of the SV-2 design, rendered to
   images by a mise task. Where the progress page has a figure, it is the spec for the redraw.
8. Every number and dated claim traces to the committed research dossiers, the local Athena
   dossier, or the repositories, and no claim goes past its evidence.
9. The root's mise pins presenterm, typst and resvg, so currency covers them, and the check
   passes.

**Test seams**
- The render task: every diagram compiles and renders.
- presenterm's export of the deck, which parses every slide.
- `mise run check`.

**Slices**
1. Tools pinned, render, present and export tasks, the SV-2 design copied, and the deck skeleton
   with its section dividers.
2. Orientation and Elemental Architecture, with their diagrams.
3. Agentic Software Factory, with its diagrams.
4. Monolithic vs Elemental, with its diagrams.
5. The closing, speaker notes, and a pass over detail level and the Athena rule.

**Out of scope**

The live demonstrations, the Mikoshi image, the analysis scenarios, the rehearsal captures and the
full rehearsal, all of which belong to `demonstrations`; auth; compose changes; any release.

**Door**

Two-way: the work is files in the root, and nothing is released.

## Decisions

- bunrei-notes: contract notes link Bunrei's `client` at `client/v0.4.0` and its docs at commit
  `5b7a01c` for what Bunrei defines, stating only cross-service rules. Rejected: restating, which
  pushes `events.md` past its budget.
- bunrei-notes: contract notes link docinfer v0.7.0, docproc v0.11.0, go-web-sdk v0.20.0, the
  versions the linked client tag requires. Rejected: the pending edits' per-note versions.
- bunrei-notes: the docproc draft link at `fab8e70` is provenance, not a version pin; cmd/docinfer
  links pin that module's own tag, v0.5.0, which requires docinfer v0.7.0.
- event-sequence-notes: web-app-sdk's docs are linked at the commit its release tag was built
  from (`2e26e68` for v0.3.0), since release tags hold no `docs/`; the pin moves with the tag.
  Rejected: `main`, which can describe a contract the pinned `sseSequence` doesn't speak.
- bunrei-service: the root holds its own bulk Torii key, consumer `capstone-data-intelligence`.
  Rejected: a copy of Bunrei's `bunrei` key.
- bunrei-image: the root stack runs one PostgreSQL server, `postgres` (5439), whose init script
  creates roles and databases `bunrei` and `mikoshi`. Role `mikoshi` is a superuser because
  pgvector 0.8.7 doesn't mark `vector` trusted and Mikoshi's migrator creates it. Rejected: the
  init script creating `vector`, which makes the stack create an extension and is unproven
  against sqlate's `ALTER EXTENSION`.
- mikoshi-image: the stack's Mikoshi presents the root's bulk `AI_GATEWAY_TOKEN` as its
  embedding and agent token, and a caller-exported `MIKOSHI_EMBEDDING_TOKEN` or
  `MIKOSHI_AGENT_TOKEN` overrides it (`development-secrets.md`). The interactive key waits for
  `mikoshi-service`, since `hosting key issue` writes only `AI_GATEWAY_TOKEN`.
- mikoshi-image: Mikoshi's image releases only when a `.showcase` task needs a newer one, and that
  task's brief plans it; `.mikoshi` briefs carry no image Release line.
- demo-load: the uploader is a root Go command on go-web-sdk's `upload.Client`. Rejected:
  draft-16 in bash and curl; go-cli-sdk, whose command graph a single verb leaves empty.
- ingest-fixes: `.mikoshi` `upload-types` adopts this task's releases: go-web-sdk v0.21.0, and
  an untyped item's `media_type` refined from `application/octet-stream` with docproc's
  `route.MediaType`, as the root's uploader types its files. This session sends `.mikoshi`'s
  agent the details at SHIP. Rejected: gabriel-vasile/mimetype, a second detector that can
  disagree with Bunrei's routing; web-app-sdk sending `application/octet-stream`.
- ingest-fixes: the root stack keeps Mikoshi `image/v0.1.0`, since the demo's live files, `.ogg`
  and `.docx`, are typed by browsers.

## Pending edits

- coordinator · roadmap/shared-secrets-lint.toml: add capstone-bunrei, capstone-mikoshi, and
  capstone-data-intelligence to its repos, which each carry a copy of the secrets lint.
- architecture · `standards/go-elemental/principles/release-and-ci.md`, containers: an image is
  self-contained, building every artifact it embeds inside its own Dockerfile.
- coordinator · roadmap/bunrei-backlog.toml: add to its summary that docinfer keys go-ai's
  default transcription instruction in route mode too, which route mode never sends; key it in
  chat mode only, at the transcription key's next request version.
