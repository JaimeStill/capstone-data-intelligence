# goal · capstone.data-intelligence.showcase

- **State:** building
- **Task:** ingest-fixes
- **Branch:** ingest-fixes

## Tasks

1. [x] bunrei-notes
2. [x] event-sequence-notes
3. [x] bunrei-service
4. [x] bunrei-image
5. [x] mikoshi-image
6. [x] demo-load
7. [ ] ingest-fixes
8. [ ] presentation
9. [ ] mikoshi-service
10. [ ] acceptance

## Task brief · ingest-fixes

**Problem**

`demo-load` found three faults below the root.

- Ghosts in the Machine's transcript ends with go-ai's transcription instruction. The video's
  last window, which holds no speech, came back as the instruction's formatting half. go-ai's chat
  mode sends the audio before the instruction, while Gemma 4's model card puts audio after the
  text. docinfer's cache key leaves out go-ai's default instruction, so a corrected request would
  still be served the cached echo.
- The root keeps its own table from docproc's kinds to media types, which belongs beside the
  signatures it reads.
- A browser gives some files no type, such as `.one`, `.msg`, and `.heic`. web-app-sdk then sends
  no Content-Type, and go-web-sdk's upload handler refuses the creation. go-web-sdk's own Go client
  leaves the header out the same way. draft-16 doesn't require the header, and RFC 9110 lets a
  recipient assume `application/octet-stream`.

**Behaviors**

1. go-ai's chat-mode `Transcribe` sends one user message: the instruction text, then the audio.
   Route mode is unchanged.
2. Sent through the `audio` alias with the default instruction, the stored last window of Ghosts
   in the Machine returns a transcript that holds none of the instruction.
3. docinfer's transcription key carries request version 4 and, when the prompt is empty, go-ai's
   default instruction for the language. A transcript cached under the previous key is a miss.
4. docproc's `route.MediaType` takes `At`'s inputs and returns the media type of the content as
   `At` routes it:
   - a kind's type by its signature;
   - within a ZIP, an ODF package, or an OLE2 file, the name's extension first: the OOXML,
     OpenDocument, and legacy office types, `application/vnd.ms-outlook` for `.msg`, and
     `application/zip`;
   - for content of no signature, `text/plain` when it routes to text, `message/rfc822` when it
     routes to a message, and `application/octet-stream` otherwise.

   It returns an error only for the reader's own.
5. go-web-sdk's upload handler takes a creation with no Content-Type and keeps
   `application/octet-stream` as its media type. A Content-Type that isn't a type/subtype is still
   refused with 415.
6. Bunrei runs on go-ai v0.7.0, docinfer v0.8.0, docproc v0.13.0, and go-web-sdk v0.21.0, and
   `image/v0.1.1` publishes it.
7. The root's uploader takes every dataset file's Content-Type from `route.MediaType`, and each
   is the type the root's table gave it.
8. After `stack:reset` and `stack:mikoshi` on Bunrei `image/v0.1.1`, `dataset:live` passes with
   every item `completed`, and no transcript chunk holds "Follow these specific instructions".

**Test seams**

- go-ai's unit tests read the chat request `Transcribe` encodes, through the recorded chat
  server.
- A probe sends the stored last window through go-ai to the `audio` alias, before and after the
  reorder, and records both replies in Progress. Behavior 2 is proved by the probe, not by a
  committed test.
- docinfer's tests of the transcription `Identity` and `Key`.
- docproc's route tests, with fixtures for each kind and container extension.
- go-web-sdk's handler tests: a creation with no Content-Type, and one with a malformed type.
- The root's uploader tests, and the live tier's `dataset:live`.

**Slices**

1. **Upgrades: docproc.** Done when currency reports only held items and the check passes.
2. **Upgrades: go-web-sdk.** Done when currency exits 0 and the check passes.
3. **Upgrades: go-ai.** Done when currency exits 0 and the check passes.
4. **Upgrades: docinfer.** Done when currency exits 0 and the check passes.
5. **Upgrades: capstone-bunrei** (go-core v0.15.0, go-messaging and `nats` v0.10.0). Done when
   currency exits 0 and the check passes.
6. **docproc's `route.MediaType`**, with its doc and changelog. Proves behavior 4.
   **Checkpoint:** SHIP tags docproc `v0.13.0`.
7. **go-web-sdk's untyped creation**, with its doc and changelog. Proves behavior 5.
   **Checkpoint:** SHIP tags go-web-sdk `v0.21.0`.
8. **go-ai's instruction before the audio**: the request, its docs, and the changelog, then the
   probe on the stored window. Proves behaviors 1 and 2. If the reordered request still echoes the
   instruction, BUILD escalates with the replies, for a decision on an echo guard.
   **Checkpoint:** SHIP tags go-ai `v0.7.0`.
9. **docinfer's re-key**, on go-ai v0.7.0. This closes bunrei-backlog's default-instruction item.
   Proves behavior 3. **Checkpoint:** SHIP tags docinfer `v0.8.0`.
10. **Bunrei on the releases**, its image changelog, and the image tier. Proves behavior 6.
    **Checkpoint:** SHIP tags capstone-bunrei `image/v0.1.1`.
11. **The root on the releases**:
    - Bunrei's `FROM` pins `0.1.1`;
    - the uploader calls `route.MediaType`, and the root's table goes;
    - the upload note says the creation's Content-Type is optional, defaulting to
      `application/octet-stream`;
    - the presentation note drops the Ghosts caveat.

    Proves behavior 7.
12. **The live proof**: `stack:reset`, `stack:mikoshi`, `tree load`, and `dataset:live`, with a
    search of Mikoshi's transcript chunks for the instruction. Proves behavior 8.

**Out of scope**

- Mikoshi's changes: go-web-sdk v0.21.0, refining an untyped item's `media_type` with
  `route.MediaType`, and its dev stack's Bunrei pin. They belong to `.mikoshi` `upload-types`,
  and this session sends its agent the details at SHIP.
- web-app-sdk.
- docinfer's vision request order, which goes to the backlog.
- Mikoshi's image, which the root stack keeps at `image/v0.1.0`.
- docproc's and docinfer's sub-module tags. Their requirement bumps stay Unreleased.

**Door**

- One-way: the five tags. That includes go-ai's request order, which every chat-mode caller
  sends, and docinfer's key, under which every cached transcript runs again once.
- Two-way: the root's uploader, its notes, and its Bunrei pin.

**Release**

- docproc `v0.13.0`
- go-web-sdk `v0.21.0`
- go-ai `v0.7.0`
- docinfer `v0.8.0`
- capstone-bunrei `image/v0.1.1`

## Progress

slices 12/12 committed (docproc 7d2b7d8, 821ef72; go-web-sdk bbb5dd3, 46c9d5d; go-ai 2f4ba11, f8d19ad;
docinfer f0d2b22, 957f266; bunrei e097a13, d6cc4e0, 2b14255; root 351a1ea; go-ai 53f8694 infer) · standards ✓ (root 5e6e5ea; go-ai d7f1358; go-web-sdk ca0a2f9) · spec — · editor —
- probe, slice 8: Ghosts' window 8 (sha256 7169e149…), chat mode, `audio` alias, default
  instruction, temperature 0, 3 runs each. Before: "Follow these specific instructions for
  formatting the answer: Only output the transcription, with no newlines. When transcribing
  numbers, write the digits, i.e. write 1.7 and not one point seven, and write 3 instead of
  three." After: "" (empty). Window 7 still transcribes. No echo guard.
- escalation, before slice 6: merge and tag each library at its checkpoint ahead of SHIP? yes, without stopping.
- released: docproc #52 (0f337d4) `v0.13.0`; go-web-sdk #54 (5091f3c) `v0.21.0`; go-ai #32
  (d037834) `v0.7.0`; docinfer #28 (5ba43be) `v0.8.0`; capstone-bunrei #23 (d0c5f8d) `image/v0.1.1`.
  Each merge's ci green, each release workflow green.
- live proof, slice 12: after `stack:reset` and `stack:mikoshi` on Bunrei 0.1.1, `dataset:live`
  passed (18 contexts, 43 items, 48 references; every ingest completed in 896 s). 0 chunks hold
  "Follow these specific instructions"; Ghosts' transcript ends on speech. No ErrStreamReplaced.
- redirect, after go-ai v0.7.0: bring go-ai's `tools/infer` onto v0.7.0 and flip its order tests?
  yes (the architect's addition; infer stays Unreleased).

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
- demo-load: an upload's Content-Type comes from docproc's `route` Kind. Rejected:
  gabriel-vasile/mimetype, a second detector that can disagree with Bunrei's routing;
  `net/http.DetectContentType`, which names 6 of the dataset's 12 types; an extension table.

- ingest-fixes: go-ai's chat-mode transcription sends the instruction before the audio, as
  Gemma 4's model card orders them. Rejected: an echo guard, unless the reordered request still
  echoes on the stored window.
- ingest-fixes: docinfer's transcription key carries request version 4 and go-ai's default
  instruction when the prompt is empty. Rejected: a version bump alone.
- ingest-fixes: `route.MediaType` stays in docproc, on `At`'s inputs, so a media type and a route
  come from one reading of the content. Rejected: extracting `route`; a `Kind.MediaType(ext)`
  that leaves the fallback to callers.
- ingest-fixes: go-web-sdk's upload handler records a creation without a Content-Type as
  `application/octet-stream` (RFC 9110 §8.3), and Mikoshi refines such an item's `media_type`
  with `route.MediaType`. Rejected: web-app-sdk sending `application/octet-stream`, which leaves
  go-web-sdk's own Go client refused; sniffing in go-web-sdk, whose base module is standard
  library only.
- ingest-fixes: Mikoshi's adoption is `.mikoshi` `upload-types`, which waits on this task's
  releases, and this session sends `.mikoshi`'s agent the details at SHIP. The root stack keeps
  Mikoshi `image/v0.1.0`: the demo's live files, `.ogg` and `.docx`, are typed by browsers.

## Pending edits

- coordinator · roadmap/shared-secrets-lint.toml: add capstone-bunrei, capstone-mikoshi, and
  capstone-data-intelligence to its repos, which each carry a copy of the secrets lint.
- architecture · `standards/go-elemental/principles/release-and-ci.md`, containers: an image is
  self-contained, building every artifact it embeds inside its own Dockerfile.
- coordinator · roadmap/capstone.data-intelligence.showcase.toml: `mikoshi-image`'s summary and
  proof name Mikoshi on 127.0.0.1:5000 (not 8080) and Bunrei on 3000.
- coordinator · roadmap/capstone.data-intelligence.showcase.toml: once `ingest-fixes` ships,
  `presentation`'s plan narrows the goal's `repos` to `["capstone-data-intelligence"]`; its
  remaining tasks touch only the root.
- coordinator · roadmap/capstone.data-intelligence.showcase.toml: `presentation`'s summary opens
  with a first slice that designs the live run's analysis scenarios: the questions chat answers,
  the context layers each scenario's sub-agents take (such as one per `share` branch, or
  `exercise-quiet-harbor` against the records), and the answer each should reach; the tree changes
  only where a scenario needs it.
