# goal · capstone.data-intelligence.showcase

- **State:** building
- **Task:** bunrei-notes
- **Branch:** bunrei-notes

## Tasks

1. [ ] bunrei-notes
2. [ ] event-sequence-notes
3. [ ] demo-load
4. [ ] presentation
5. [ ] services
6. [ ] acceptance

## Task brief · bunrei-notes

**Problem**

Bunrei has synced, but the root's contract notes still describe the Bunrei that was designed, not
the one that was built. Its goal record's pending edits for this repository were never applied, and
parts of the notes now contradict Bunrei's code: a single extraction field, scopes still called
planned, a `batch_bytes` default of 768 KiB, overrides that replace whole prompts, `failed` always
caused by `started`, and uploads kept only in blob storage. Mikoshi's `ingest`, the coming
`acceptance` run, and `presentation` all read these notes. This task brings them up to date. Where
Bunrei's `client` module or docs already define a detail, the note links to it; the notes keep
stating the rules both services rely on.

**Behaviors**

1. Each note that names a detail Bunrei's `client` module defines (event type and extension names,
   problem types, the prompt-override Commands and Queries, the client's tags and the versions each
   requires) links that module at `client/v0.4.0`, its package documentation or changelog, and does
   not restate it. The Bunrei protocol note's Go block of client types becomes such a link; its
   sentence leaving release versions out says the client changelog carries them.
2. Each note that relies on Bunrei's own docs (job events, prompt overrides, configuration) links
   them at capstone-bunrei commit `5b7a01c9c941dae4508aef9c88d3e9db9a02c0a9`.
3. Every docinfer, docproc, and go-web-sdk link in the chunks, protocol, and events notes points at
   docinfer v0.7.0, docproc v0.11.0, and go-web-sdk v0.20.0, and at no other versions of them.
4. The chunks note states a source's text SHA-256 by which field is present: its `sha256`, else its
   output's `sha256`. A metadata source may carry the record output it renders; that output's
   `sha256` is the record's, and the source's `sha256` is the rendered text's.
5. The protocol and events notes say `.bunrei` `state` created the `client` module with the job
   types and `.bunrei` `api` completed and released it, and that the client's wire version is `1`,
   the one in `urn:standards-lab:bunrei:client:1`.
6. The protocol and upload notes say Bunrei keeps an upload as PostgreSQL rows over chunks in blob
   storage; the store remains Bunrei's own.
7. The protocol note says Submit and CompleteUpload each take three optional extracts (per source,
   over the document, over a video's timeline), refused when together they marshal past 256 KiB so
   `queued` stays under NATS's 1 MB `max_payload`. No note calls the document or timeline scope
   planned.
8. The events note says `queued` carries the three extracts, and an `inference` from a document or
   timeline extraction carries `scope`.
9. The Athena note says the document-scope and video-timeline extractions are built.
10. The events note's lineage says a part's event ID is minted per attempt, so a `causationid` can
    name a part event never appended; a part's lineage is docproc's part ID and parent; `failed`
    has no `causationid` when the job never started.
11. The events note's Envelope adds that a resumed attempt re-sends replayed content under new event
    IDs, so a consumer also de-duplicates content on `source` and docproc's part ID.
12. The events note says a result batch is bounded by Bunrei's `batch_bytes`, at most 768 KiB, with
    its stated reason, and names no default that disagrees with Bunrei's configuration.
13. The protocol note states the prompt split (an override replaces a stage's default instructions;
    the specification is fixed per profile and stage in configuration; sent as instructions, a
    blank line, then the specification) and immutability (once an attempt's start resolves an
    override, its Update and Delete are refused with a 409). It no longer says an override replaces
    "the prompts"; the full Command and Query set is carried by behavior 1's link.
14. The protocol note no longer says `.bunrei` `api` will choose the problem types; Bunrei's own
    refusals use the `urn:standards-lab:bunrei:problem:` types, linked as in behavior 1, and the
    upload keeps go-web-sdk's and the draft's types.
15. Each note's statement of which tasks a change reaches still lists every task it reaches.
16. Every note stays within lint-context's 1,500-word budget, and every link resolves at its ref.

**Test seams**

- The root's check: lint-context, with its note budgets, and lint-references.
- A read of each changed passage against Bunrei's code and docs at `client/v0.4.0` and commit
  `5b7a01c`, and against docinfer v0.7.0 and docproc v0.11.0.

**Slices**

1. **Upgrade.** The development stack's SeaweedFS image moves 4.55 → 4.56. Done when the currency
   command exits 0 and the check passes, the stack's S3 healthcheck still green.
2. **Version pins.** The chunks, protocol, and events notes link the one dependency set (behavior 3).
3. **Chunks.** Source text SHA-256 rule and metadata record outputs (behavior 4).
4. **Protocol.** Client types as a link; ownership and wire version; uploads in PostgreSQL; three
   extracts and the cap; prompt split and immutability; problem types (behaviors 1, 2, 5–7, 13,
   14), with the upload note's ownership line (behavior 6).
5. **Events.** Ownership and wire version, extracts and `scope`, lineage, replay de-duplication,
   `batch_bytes`, linked where Bunrei defines them (behaviors 1, 2, 5, 8, 10–12), within budget.
6. **Athena.** The scopes are built (behavior 9).

From slice 2 on, each slice is done when the check passes and its passages agree with Bunrei's code
on a read, and ends by checking the lists of tasks a change reaches (behavior 15).

**Out of scope**

- The events note's "The browser's transport" section, which `event-sequence-notes` takes.
- Mikoshi's own sections of the events note.
- capstone-mikoshi's goal-record item about override-library sharing.
- Bunrei's pending edits to other repositories, already applied.
- Changing Bunrei, docinfer, docproc, or go-web-sdk.
- The dataset, compose services, and acceptance work.

**Door**

Two-way. Prose and one development image tag on a branch; nothing is released.

## Progress

slices 6/6 committed · standards ✓ · spec ✓ (1 gap round) · editor ✓

## Decisions

- bunrei-notes: contract notes link Bunrei's `client` at `client/v0.4.0` and its docs at commit
  `5b7a01c` for what Bunrei defines, stating only cross-service rules. Rejected: restating, which
  pushes `events.md` past its budget.
- bunrei-notes: contract notes link docinfer v0.7.0, docproc v0.11.0, go-web-sdk v0.20.0, the
  versions the linked client tag requires. Rejected: the pending edits' per-note versions.
- bunrei-notes: the docproc draft link at `fab8e70` is provenance, not a version pin; cmd/docinfer
  links pin that module's own tag, v0.5.0, which requires docinfer v0.7.0.

## Pending edits

- none
