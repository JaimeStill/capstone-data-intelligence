# Research: how the standards, spikes, and libraries came together

Gathered 2 December 2026, read-only, from the git history and files of `~/architecture`
(github.com/standards-lab), `~/experiments`, and `~/capstones`, as source material for the
`presentation` task's Agentic Software Factory and Elemental Architecture sections. Every date is
2026. Each claim cites a repository, a path, or a commit so it can be checked before it reaches a
slide. A figure here is a snapshot; recheck one that a slide states as current.

## 1. Timeline

| Phase | Dates | What happened | Evidence |
|---|---|---|---|
| Workflow v0 | 06-30 → 08-02 | marathon v0.1.0, the standalone core workflow, then a docs tier, project kinds, workspace coordination, and a writing voice (v0.2 to v0.5.1). 18 commits across June and July. | `claude-plugins` 7d4c284 (06-30); tags `marathon/v0.1.0` to `v0.5.1` |
| First libraries and standard | 08-19 → 08-31 | go-core, go-web-sdk, and go-database tagged v0.1.0 on 08-19, and the template followed on 08-20. The architecture repository opened on 08-20 with 6 principles. Six Go Elemental pages landed on 08-31. | first tag of each repository; the dates `architecture/principles/*.md` were added |
| Coordinator and first spike | 09-01 → 09-23 | The coordinator was bootstrapped on 09-01 with the orientation brief and `interview.md` (e32ebd9, 8828d92). spike-sql-dsl began on 09-02 and became sqlate v0.1.0 on 09-04. Five more principles landed on 09-08, among them validation-first, rolling-currency, and context-architecture. | `standards-lab` log; `architecture` log |
| Infrastructure libraries | 09-15 → 10-13 | First tags: go-observability 09-15, go-storage 09-18, blobfs 09-24, go-cli-sdk 10-12, go-messaging 10-13. go-web-service, the reference service, took 339 commits over September and October. | first-tag dates; `go-web-service` commits by month |
| Software-factory redesign | 10-01 → 10-05 | marathon v0.16.0 made the workflow a software factory (10-01). v0.16.1 made spikes goals and added `intake`, v0.17.0 added currency, and v0.18.0 added the release gate and the first eval suite (the last two on 10-05). | `plugins/marathon/CHANGELOG.md` |
| Research wave | 10-09 → 11-21 | 31 of the 37 spikes ran in this window: model hosting, engines, gateway, and placement; the AI pipeline (364 commits, 10-26 → 11-09); the web stack, from html-design to html-go-wasm; and spike-graph. | first and last commits under `~/experiments/*` |
| Capstone planned | 11-09 | The plan commit "plan capstone: the experiments reorganized around capstone.data-intelligence". The design note and page were then edited on 16 separate days before the build began. | `standards-lab` 7c12a6f, ec363fb; the log of `docs/data-intelligence.md` |
| Graduation wave | 11-12 → 11-26 | First tags: go-ai v0.1.0 and docproc on 11-13; web-foundation v0.1.0 on 11-18; docinfer and web-app-sdk v0.1.0 on 11-19; webappgen v0.1.0 on 11-23; the pgvector sub-modules on 11-24. Web Elemental was drafted on 11-23, and ai-hosting and docs-corpus were built in the same window. | first-tag dates; `standards-lab/context/waves.md`, waves B and C |
| Harness hardening | 11-18 → 11-25 | marathon v0.19.0 to v0.24.1, seven releases in six days. They added lint-context, word budgets, Go tool binaries, `[remote] checks`, a narrower repository lock, and SHIP fixing its own failing checks. | CHANGELOG; tags 11-20 to 11-25 |
| Capstone build | 11-27 07:27 → 12-02 | The three capstone repositories were created in the same minute. They hold 834 commits and 84 merged PRs so far. | section 4 |

Scale:

- 11,475 commits across 66 repositories: 6,139 in `~/architecture` (26 repositories), 4,502 in
  `~/experiments` (38 directories), and 834 in `~/capstones`.
- 5,393 commits and 297 release tags existed in `~/architecture` before 11-27.
- November alone: 402 of claude-plugins' 652 commits and 364 of standards-lab's 796.

## 2. Graduation map

Source: `standards-lab/references.md`, "Experiments — archived spikes", and each library's
Lineage line. The rule behind it is in `architecture/architecture.md`: "A proven pattern sinks to
the lowest level at which it is generic."

| Spike | Question, in brief | What it became |
|---|---|---|
| spike-sql-dsl | Can the SQL-to-Go layer run on authored `.sql` files? | sqlate |
| spike-blobfs | Does a SQL-backed virtual directory over any object store hold up? | blobfs |
| spike-messaging | Can one broker-agnostic CloudEvents contract, with an outbox, run on JetStream and in memory? Yes: 8 evidence items and a 30-round exercise. | go-messaging (lineage 46a9f5a); go-core's `event` and `reactor` |
| spike-cli-architecture | Can a CLI drop cobra for a standard-library `flag` dispatcher with per-command dependencies? Yes. | go-cli-sdk; go-core's graph and lifecycle |
| spike-s3-storage | Does go-storage's `Client` hold over S3 (SeaweedFS)? | go-storage's `s3` provider |
| spike-graph | Does go-core's candidate `graph` API shorten real composition roots? Yes: go-web-service's root went from 460 lines to 411, and from 21 closures to none. | go-core's breaking graph release |
| spike-harness-driver | Can Go drive Pi, Claude Code, or OpenCode? Yes, through a workflow layer of about 1,800 lines. | It settled go-ai's two surfaces; not graduated yet (`experiment.harness` is planned) |
| spike-model-hosting, -engines, -layout, -gateway; spike-hosting-upgrades | Which engine, placement, gateway, and upgrade convention serve the local hosts? | ai-hosting: the Torii gateway on agentgateway, the vLLM rows, and the upgrade skill |
| spike-ai-pipeline, with -client, -processing, -office, -mail, -onenote | Can a Go model client and processing layer carry a transactional, evented pipeline that a browser follows live? Yes for the client and the processing. | go-ai; docproc and its three tools; docinfer. The pipeline and browser parts moved, still unproven, into the capstone. |
| spike-html-design | Can one tagged, native design baseline be consumed by version? | web-foundation's style baseline (v0.7.0, the frozen reference) |
| spike-html-conventions | Which conventions does the native web stack build on? | the v1.client.stack conventions; Web Elemental |
| spike-html-packages, with 3 layer repositories | How are layers packaged and released by tag? | one repository per layer, with plain `vX.Y.Z` tags |
| spike-html-apps, with 5 layer repositories | Do the layers hold up composing the capstone's UI over a backend? | web-foundation, web-components, web-app-sdk, and web-tooling; go-web-sdk's `web.NewClient` (v0.18.0); webappgen's starter |
| spike-html-hosting, with 5 repositories | What do Pages sites look like as native web? | web-icons; `sl-settings` and `sl-shortcuts`; the reference for the planned `sites` goal |
| spike-html-go-wasm | Can a page run workspace Go through WebAssembly? | web-tooling's pinned font set; the planned site demos |

A spike's answer can also be corrected later. spike-model-engines answered "llama.cpp in a
container", and the catalog records that "vLLM superseded that answer on every workstation."

## 3. Lessons learned and applied

1. **Seven stops per task made the architect a micromanager.** The recovered note
   `context/marathon-factory.md` in claude-plugins (deleted, but readable in git history) counts
   about seven stops per `start` under v0.15. v0.16.0 cut them to two touches: approving the task
   brief and accepting the session brief.
2. **Two reviewers, so code that follows the conventions can't pass if it's wrong.**
   `skills/marathon/behavior/delegation.md`: "Standards and spec run in separate contexts, so work
   that follows every convention but builds the wrong thing can't pass on its conventions."
   v0.16.0 split the reviewer into `standards-reviewer` and `spec-reviewer`.
3. **The implementer never loads the standards whole.** In the same file: whole standards cost
   context the implementer needs for exploring, editing, and debugging, and "quoted lines cost
   less than a fix at standards review."
4. **Notes state only what validated work proved.** v0.9.0 deferred context edits until after
   validation, and v0.14.0 made notes state "what is true now", with no history. It is now an
   invariant in `mechanics/pipeline.md`.
5. **Rules became checks, not prose.** The recovered note `context/harness-optimization.md` cites
   the point that prose rules are where agents write justifications. The result was
   `lint-context`, word budgets, and `lint-references` (v0.19 to v0.21). "A check's failure
   message names its fix."
6. **Tests that lie.** `agents/standards-reviewer.md` sweeps for tests that are tautological,
   sensitive to structure, unable to fail, or sensitive to the environment. The last kind was added
   in v0.24.0 after a retro (claude-plugins be624e6), and the capstone applied it in
   capstone-data-intelligence 94667d7 and 5e6e5ea.
7. **A narrower lock, so goals can share libraries.** Since v0.23.0 (11-22), a repository is held
   "only while it is off its default branch", so "two goals that list the same library no longer
   wait on each other for their whole lives". Five days later, three capstone goals shared
   go-messaging, docinfer, and go-web-sdk.
8. **Currency runs before the work.** Since v0.17.0 (10-05), PLAN runs a currency command first,
   so every task opens with its upgrade slices. Evidence: slice 1 of `ingest-fixes` in each library
   (docproc 7d2b7d8, go-web-sdk bbb5dd3). The principle is `architecture/principles/rolling-currency.md`.
9. **SHIP fixes a failing check instead of stopping.** Added in v0.24.0, from a retro on failing
   checks at ship (be624e6): fix it on the branch, and escalate only after two fixes fail.
10. **Eval cases come from observed failures, and judges can't gate.** `context/harness-testing.md`:
    the seed case came from 0.16 sessions where the architect rejected rounds. The gate uses
    deterministic graders only, since the LLM judge "failed a round in all three runs that the same
    model, given the same criteria outside eval, passed."
11. **When prose rules on line wrapping failed, a hook took over.** The CHANGELOG records the
    line-width grader failing "in seven of 27 runs" despite the rules, and a display hook has
    rewrapped the output since v0.22.0.
12. **Decisions keep only what binds a later task.** Since the v0.19 era, the editor drops a
    Decision once the code expresses it (`mechanics/goal-record.md`). The capstone's goal records
    are therefore mostly "Rejected:" lines.
13. **A retro routes to design first.** `commands/retro.md`: "a design change that makes the
    mistake impossible now ranks ahead of a check that catches it."
14. **Capstone UI trouble became principles and a workflow change within a day.** The retros on
    Mikoshi's chat client and web regions on 12-01 produced the scroll-regions principle
    (architecture 42125f8), four Web Elemental principles (87e6447), and marathon v0.26.0's ASCII
    layout sketches and overflow captures (claude-plugins bf9325d).
15. **Capstone decisions were promoted to principles at sync.** Two of Bunrei's decisions became
    `association-immutability.md` and `service-client-module.md` (architecture bfeed77, 11-29
    19:21): "data becomes immutable only once it makes an association", and "everything that
    crosses Bunrei's boundary lives in `client`".
16. **External harnesses replaced the in-house agent runtime.** `standards-lab/context/ai-strategy.md`:
    a Claude Code project of "about 570 lines of markdown against about 11k lines of Go" drove the
    pivot away from tau.
17. **System tools over reimplementation.** `standards/go-elemental/principles/system-tools.md`
    (11-13), first proven in spike-ai-pipeline: Go runs mature Linux tools through adapters it
    owns.
18. **Agent material kept apart from what people read.** `principles/agent-separation.md` (11-28)
    and marathon v0.25.0 moved agent state into `.agent/`, and the change reached every repository
    during the capstone (capstone-data-intelligence e08d666).
19. **Measure before optimizing.** `standards-lab/context/ci-economy.md` measured 1,855 CI runs and
    left the optimization in the backlog: it would save only 7 to 8 hours a quarter.

## 4. The capstone's build speed

All three repositories have a first commit at 11-27 07:27 (-0500): 79e6cf3, 8f9345b, and d857e5c.
Bunrei and Mikoshi were generated from go-web-sdk-template.

| Repository | Commits | Merged PRs | Tasks | Releases | Size (tracked lines) |
|---|---|---|---|---|---|
| capstone-data-intelligence | 191 | 24 | foundation 6 of 6; showcase 7 of 10 | none | contracts, the compose stack, the dataset tools |
| capstone-bunrei | 181 | 23 | 17 of 17, synced 11-29 19:23 (5b7a01c) | `client/v0.1.0` to `v0.4.0`, `image/v0.1.0`, `image/v0.1.1` | 8.6k Go, 13.3k Go tests |
| capstone-mikoshi | 462 | 37 | 27 of 38, with `event-relay` in progress | `image/v0.1.0` | 18.7k Go, 28.5k Go tests, 26k TypeScript, 2k SQL |

**Pace**

- Day one, 11-27: 192 commits across the three repositories.
- The foundation goal shipped and synced all six of its tasks (chunks, protocol, events, stack,
  athena-mapping, demo-dataset) between 07:27 and 15:12 that day.
- The Torii gateway task merged in ai-hosting at 09:13 the same morning (256f073).
- Mikoshi's first service PR (web-shell) merged at 09:14, 1 h 47 min after the repository was
  generated.
- Bunrei was complete in about two and a half days.

**What it leaned on**

- Bunrei's `go.mod` requires 19 workspace modules and one third-party module directly (nats.go):
  docinfer, docproc, go-ai, go-core, go-database, go-messaging, go-storage, go-web-sdk, sqlate, and
  their sub-modules.
- Mikoshi's web client runs on four `@standards-lab` packages plus Lit.
- Each repository's `STANDARDS.md` points to the architecture pages that apply to it.

**What it pushed down into the libraries**

- 64 library release tags were cut in `~/architecture` from 11-27 on, against 297 before. By
  library: go-messaging 18, docinfer 13, docproc 10, and go-core, go-web-sdk, and go-ai 3 each.
- Each missing capability went into a library, not a service:
  - expected-sequence append, the work queue, and follows into go-messaging (v0.4.0 → v0.10.0);
  - the SSE codec into go-core (v0.14.0), its writer into go-web-sdk (v0.20.0), and go-ai reading
    through it (v0.6.0), in three consecutive tasks merged on 11-28 at 07:32, 08:26, and 09:27;
  - resumable upload into go-web-sdk (v0.19.0) and web-app-sdk (v0.2.0), both on 11-27;
  - the `profile` package into docinfer (v0.7.0).
- go-database, go-storage, sqlate, blobfs, go-observability, and go-cli-sdk needed no release.

## 5. Agents working across the layers

- **`ingest-fixes`: one task across six repositories in two hours.** The live demo load found three
  defects, and one task fixed them in docproc, go-web-sdk, go-ai, docinfer, capstone-bunrei, and
  capstone-data-intelligence. On 12-02:
  - 08:03: the brief was approved (245b596).
  - 08:54 to 08:58: docproc v0.13.0, go-web-sdk v0.21.0, and go-ai v0.7.0 were tagged.
  - 09:08: docinfer v0.8.0 was tagged on top of go-ai.
  - 09:17: Bunrei `image/v0.1.1` was tagged.
  - 09:25: the root pinned all of them (351a1ea).
  - 10:03: the task merged (5398f22), with a live proof.
- **`event-relay`: one brief with ordered release checkpoints.** Mikoshi's goal record plans
  go-core v0.15.0, then go-messaging v0.10.0, then `nats/v0.10.0`, then "Mikoshi on the new tags,
  with no replace directive". The spec-reviewer found that an idle follow missed a recreated
  stream, and the fix shipped as `nats/v0.10.1` inside the same task.
- **Rejected alternatives show agents choosing the layer.**
  - The SSE codec lives in go-core's `sse` package. Rejected: a Mikoshi-local relay package,
    tmaxmax/go-sse, and r3labs/sse.
  - go-core's `event` owns the CloudEvents JSON format. Rejected: Mikoshi-local code, and sdk-go.
  - Bunrei's `profiles`. Rejected: Bunrei's own copy of cmd/docinfer's config.
- **Published versions only.** Mikoshi "imports the published version, never a replace directive",
  and a check fails if Bunrei's `client` requires the root module.
- **Pending edits carry findings back down.** Mikoshi's record queues items for the next minor of
  go-ai, go-web-sdk, go-messaging, web-app-sdk, sqlate, and ai-hosting, and three edits to
  architecture pages.
- **Contracts first.** Three contract notes written on the morning of 11-27 let Bunrei and Mikoshi
  be built side by side; a task blocked on another opens with "Waits on".
- **Graduation is staged inside the service.** Mikoshi's agent loop lives in its `sdk/`, written to
  move into go-ai, and its check holds the loop's imports to go-ai and the standard library.

## 6. Quotable facts and figures

- "Clear architectural principles and standards, broken down into appropriately layered
  boundaries, optimize the utility of agentic workflows." (`standards-lab/briefs/orientation.md`)
- "A handful of deliberately sourced dependencies can be held pinned and current; fifty cannot."
  (`architecture/architecture.md`)
- "The implementer makes it work, and the standards-reviewer makes it good." (the recovered
  `marathon-factory.md`)
- "The architect engages twice per task." (marathon CHANGELOG, v0.16.0)
- 150 days of groundwork (06-30 → 11-27), then six days of capstone.
- 37 spikes, 4,502 commits of research, and 20 principles, added between 08-20 and 11-29.
- 46 workflow releases: marathon went from v0.1.0 to v0.26.0 in five months.
- 297 library and tool releases before the capstone began, and 64 more in its six days.
- Three repositories, 834 commits, 84 merged PRs, and 7 releases since 11-27 07:27.
- The foundation's six tasks, three shared contracts, the compose stack, a mapping onto Athena, and a
  demo dataset among them, in 7 h 45 min on day one.
- One fix across four libraries, a service image, and the integration root in two hours.
- 1,855 CI runs, 98% green, and 672 merged PRs since 09-01, with a median PR CI of 1.3 minutes
  (`context/ci-economy.md`).
- 250 PRs merged across the workspace and the capstones since 11-27; 7 were fix-forward branches.
- The baseline workload: 299 files; docproc 123.5 s, docinfer 2.3 h, and a cached rerun 1.4 s
  (`context/data-intelligence.md`).

## 7. Limits of the evidence

- **The capstone isn't finished.** Mikoshi is at 27 of 38 tasks and the showcase at 7 of 10. The
  acceptance run over the 299-file corpus, the recovery scenario, and evidence items 7, 8, 10, and
  15 haven't been shown end to end. "Under a week" means a running stack from published images,
  with live ingest.
- **The libraries weren't complete.** 64 releases in six days show the capstone drove real library
  work, especially in go-messaging (18 tags, 90 commits). The point is that each missing capability
  went into a library quickly, not that nothing was missing.
- **Several key libraries were about two weeks old.** go-ai, docproc, and docinfer first tagged
  between 11-13 and 11-19, and the web stack between 11-18 and 11-23. Web Elemental is still a
  draft.
- **Earlier R&D predates the 150 days.** herald, tau, Athena, and spike-ai-pipeline informed the
  design (`references.md`, "Prior R&D").
- **Planned, not built.** v1.auth, v1.data, v1.deployment, and v1.middleware are planned, and
  v1.observability, retrieval, and cross-service tracing sit in the backlog. go-web-service, the
  v1.0 reference, has no version yet.
- **Defects happened, and the workflow caught them.** Examples: a `hybrid-search-fix` 18 minutes
  after a merge, the `relay-race` flaky-test task, a browser-test flake in rules-client's CI, and
  the `nats/v0.10.0` hang.
- **One architect with agents.** Commits run from about 05:50 to 23:30 each day, with 41 plan PRs
  in six days. Scaling to a team comes once the full standards are in the reference architecture.
- **Light gates.** The coordinator's `CLAUDE.md` says no repository rooted there runs CI, so its
  merges wait on no checks.
- **The workflow's own eval coverage is thin.** marathon's gated eval suite has one case, and
  SHIP's git behavior can't be exercised by evals (`harness-testing.md`).
- **No measured baseline against a monolith.** The comparison rests on the architecture and the
  Athena mapping (`context/athena.md`), not on a measured effort comparison.
