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
9. [x] mikoshi-service
10. [ ] acceptance

## Task brief · mikoshi-service


**Problem**

The talk runs tomorrow on Mikoshi as `signal-flow` left it, but the root's stack still pins
`image/v0.1.0`, and Mikoshi presents the root's bulk-class key. The dataset holds back two files
for live upload, and three tree edits the simplified demo no longer makes. The deck's
Demonstrations divider has nothing after it. The architect narrows the demo to four beats and
folds `demonstrations` into this task.

**Behaviors**
1. capstone-mikoshi's `image/CHANGELOG.md` records `v0.2.0`, which covers the work since v0.1.0
   (signals and stages, ingest retry and item delete, chat, search, analyses, sub-agents). Its
   release publishes `ghcr.io/jaimestill/capstone-mikoshi:0.2.0`, `0.2`, and `latest`.
2. `compose/mikoshi/Dockerfile` pins `capstone-mikoshi:0.2.0`, and `context/stack.md` says so.
3. The stack's Mikoshi presents its own interactive-class key, consumer
   `capstone-data-intelligence-mikoshi`, held in the root's `fnox.toml` as
   `MIKOSHI_GATEWAY_TOKEN`. `stack:mikoshi` grants it, and `compose/mikoshi.yml` falls back from
   `MIKOSHI_AGENT_TOKEN`/`MIKOSHI_EMBEDDING_TOKEN` to it. Bunrei keeps the bulk
   `AI_GATEWAY_TOKEN`. `hosting key issue` writes only `AI_GATEWAY_TOKEN`, so the key is issued into
   a scratch fnox under `.agent/state/` (the root's recipients) and set into the root by stdin.
   ai-hosting's `compose/torii/keys.toml` is committed and pushed, and gb10-2 renders it.
4. `dataset/dataset.json`: `ghost-tape-no-10` and `opord-26-03-v2` lose `live`, so `tree load`,
   `tree reset`, and `dataset:live` treat them like every other file; `live_steps` is removed. A
   new file entry, `test-pst`, `testPST.pst`, in `tour/mail`, from corpus
   `email/pst/tika/testPST.pst`. `dataset tree check` passes. The live-entry support in the code
   stays, with no entries. `context/dataset.md` says the definition declares no live entries.
5. The deck holds four demonstration slides after the Demonstrations divider, in role names
   (Mikoshi → the workbench, Bunrei → the document processor, Torii → the model gateway), each
   readable without the live run:
   - **Startup and initialization**: `stack:reset`, `stack:mikoshi`, `dataset:live`; about 15
     minutes of ingest, staged before the talk.
   - **The workbench**: Settings, Help, the context tree, items, search.
   - **File uploads**: 2–3 files uploaded at once into one context; upload progress, stages, and
     Signal Flow and its events.
   - **Chat against contexts**: the three prompts verbatim (the `/share` analysis across
     `information-operations`, `intelligence`, `operations-planning`, and `psyops`; the sub-agent
     and ask-permission request over `/`; save the analysis to `/share`).
   `presentation/sources.md` and `context/presentation.md` drop what only the removed
   `demonstrations` owned, and `context/presentation.md`'s "What the live run depends on" matches
   the simplified demo (the live files now load; no live tree edits).
6. The goal record drops `demonstrations` from Tasks and adds a pending coordinator edit to
   `roadmap/capstone.data-intelligence.showcase.toml`: remove `demonstrations` from `order` and
   its `[tasks.demonstrations]`; add a task `ingress` before `acceptance` carrying
   mikoshi-service's TLS ingress (HTTP/2, no `text/event-stream` buffering, idle timeout above
   15 s); and narrow `mikoshi-service`'s summary to what shipped. The note on `.mikoshi` image
   releases stays as decided (a `.showcase` task plans each).

**Test seams**
- `mise run check` (includes `dataset tree check`).
- `mise run render` and `mise run export`: every slide parses; PDF export read by eye, with no
  overflow on the four new slides.
- Before the tag, a local build of capstone-mikoshi `main` tagged
  `ghcr.io/jaimestill/capstone-mikoshi:0.2.0`; with it, `stack:reset`, `stack:mikoshi`, and
  `dataset:live` pass, every item `completed`, including testPST.pst and both formerly-live files.
  A chat request through the stack's Mikoshi succeeds on the interactive key.
- After the release, `docker pull` of `0.2.0` succeeds, and `stack:mikoshi` reports Mikoshi ready.

**Slices**
1. capstone-mikoshi: `image/CHANGELOG.md` v0.2.0 on branch `mikoshi-service`.
2. Root: the pin, the interactive key (issue, fnox, compose, mise, ai-hosting commit, render), and
   `context/stack.md`.
3. Root: the dataset changes and `context/dataset.md`; the live run on the locally built image.
4. Root: the four demo slides, sources, `context/presentation.md`.
5. Record: tasks, decisions, and pending edits.

**Release**
- capstone-mikoshi: `image/v0.2.0`

The root merges after it, and the release workflow's run must succeed first.

**Out of scope**

The TLS ingress (new task `ingress`); screenshots of the beats; a timed full rehearsal; the
coordinator manifest edit itself (pending, for the sync); acceptance.

**Door**

Two-way, except the `image/v0.2.0` tag, which is never re-cut, and the issued key, which revoke
undoes.

## Decisions

- event-sequence-notes: web-app-sdk's docs are linked at the commit its release tag was built
  from (`2e26e68` for v0.3.0), since release tags hold no `docs/`; the pin moves with the tag.
  Rejected: `main`, which can describe a contract the pinned `sseSequence` doesn't speak.
- mikoshi-image: Mikoshi's image releases only when a `.showcase` task needs a newer one, and that
  task's brief plans it; `.mikoshi` briefs carry no image Release line.
- ingest-fixes: `.mikoshi` `upload-types` adopts this task's releases: go-web-sdk v0.21.0, and
  an untyped item's `media_type` refined from `application/octet-stream` with docproc's
  `route.MediaType`, as the root's uploader types its files. This session sends `.mikoshi`'s
  agent the details at SHIP. Rejected: gabriel-vasile/mimetype, a second detector that can
  disagree with Bunrei's routing; web-app-sdk sending `application/octet-stream`.
- presentation: the deck's figures are Typst on fletcher 0.6.0, which names node shapes by string
  and accepts only `"-|"`, `"|-"`, `"-|-"`, and `"|-|"` as an edge's `corner`. `currency` doesn't
  scan Typst package pins, so fletcher's pin is checked by hand.
- presentation: `present` runs presenterm without `-x`, since the deck runs no snippet. `export`
  passes `presentation/export.yaml`'s fixed grid, since presenterm's export fails without a
  terminal.
- presentation: presenterm 0.16.1's `--validate-overflows` doesn't fire in export mode, so a slide
  is checked for overflow by eye on a PDF export.
- presentation: figures render 3840 px wide and the slide margin is 4%, since presenterm's default
  8% margin, not the PNG's width, limited a figure's size.
- presentation: the deck names services by role, never codename: the model gateway, the document
  processor, the workbench; `presentation/sources.md` maps them for Q&A.
- presentation: the Demonstrations divider is unnumbered and follows Part 3; one closing slide,
  Where Elemental Architecture leads, follows it without a divider (the architect: one slide
  doesn't justify one), then Questions.
- presentation: in a figure, a dotted violet line is work not yet built.
- mikoshi-service: the simplified demonstration replaces `demonstrations` (the architect): four
  text slides, one per beat, and the dataset loads every file, the formerly live ones and tika's
  testPST.pst in `tour/mail` included, with no live steps. The TLS ingress becomes task `ingress`,
  before `acceptance`. Planning skipped `currency` for time.
- mikoshi-service: the stack's Mikoshi holds its interactive-class key as `MIKOSHI_GATEWAY_TOKEN`,
  since `hosting key issue` writes only `AI_GATEWAY_TOKEN`, which is Bunrei's bulk key here.
- mikoshi-service: the architect accepted two exceptions to the deck's role-name rule: the
  Demonstrations divider names Mikoshi, Bunrei, and Torii as code names, and "Startup and
  initialization" shows the `mise run` commands.
- mikoshi-service: held fnox at 1.50.0 and docproc at v0.13.0: planning skipped currency for time
  the night before the talk; 1.51.0 and v0.14.0 wait for the next task.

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
- coordinator · roadmap/capstone.data-intelligence.showcase.toml: remove `demonstrations` from
  `order` and its `[tasks.demonstrations]`. Add task `ingress`, "Mikoshi's TLS ingress", before
  `acceptance`: Mikoshi in the root's stack sits behind a TLS ingress that speaks HTTP/2 to the
  browser, with no buffering of `text/event-stream` and an idle timeout above 15 s, so
  `acceptance` keeps chat responsive during a run. Narrow `mikoshi-service`'s summary to what
  shipped: Mikoshi `image/v0.2.0` pinned, its own interactive-class key, the dataset loading every
  file with Tika's `testPST.pst` in `tour/mail`, and the deck's four demonstration slides.
- coordinator · roadmap/bunrei-backlog.toml: add to its summary that Bunrei adopts docproc
  v0.14.0. Mikoshi v0.2.0 types uploads with v0.14.0, while Bunrei `image/v0.1.1` routes on
  v0.13.0 (text by extension, HEIC by brand).
- ai-hosting · `hosting key issue` takes the name of the variable it writes the key to. It writes
  only `AI_GATEWAY_TOKEN`, so the root's Mikoshi key went through a scratch `fnox.toml`.
