# goal · capstone.data-intelligence.showcase

- **State:** building
- **Task:** demo-load
- **Branch:** demo-load

## Tasks

1. [x] bunrei-notes
2. [x] event-sequence-notes
3. [x] bunrei-service
4. [x] bunrei-image
5. [x] mikoshi-image
6. [ ] demo-load
7. [ ] presentation
8. [ ] mikoshi-service
9. [ ] acceptance

## Task brief · demo-load

**Problem**

`dataset tree load` builds only the demo dataset's context tree in Mikoshi. Nothing else is loaded
yet: not the files, not the authored records, and not the references that place them in contexts.
Until those load and their ingest completes, the presentation has nothing to search, browse, or
chat over. The load also has to repeat cleanly, so that rehearsals and the live run start from the
same state.

**Behaviors**

1. A Go command at the root, built on go-web-sdk's `upload.Client`, uploads one file per run
   through draft-16 to the Mikoshi at a given URL, under a given name. It prints the item Mikoshi
   answers with: 201 for a new item, or 200 for an existing item with the same content and name.
   On any other outcome it exits non-zero and gives the reason.
2. The command takes each upload's Content-Type from docproc v0.12.0's `route` package. Normally
   the route Kind, found from the file's signature, decides the type. Inside ZIP and OLE2
   containers the extension decides it. When docproc falls back to Text, the type is `text/plain`,
   and when the file is Unrouted, it is `application/octet-stream`. The Kind-to-media-type table
   lives in the command.
3. Before uploading anything, `tree load` checks that every non-live file is in the cache. If one
   is missing, it refuses, naming the file and `dataset source fetch`, and changes nothing in
   Mikoshi.
4. After the contexts, `tree load` loads each non-live file as a file item, then each record as a
   record item named `<id>.json`, then each declared reference. It never loads the two live files.
   An item whose type, name, and sha256 match one already in Mikoshi is left as it is, and nothing
   is created for it.
5. A record is posted byte for byte, trailing newline included, so the sha256 Mikoshi stores
   equals the sha256 of the record's file.
6. Placing a reference that's already in place changes nothing. A reference into a context the
   load skipped, because the context differs from its declaration, is reported and not placed.
7. `tree load` prints a line for each item and each reference, then a summary of what it created,
   what already existed, and what it skipped. A second load over a loaded Mikoshi creates nothing.
8. `tree reset` deletes every item that matches a dataset file or record by type, name, and
   sha256, including the items of the two live files. It then deletes the top-level contexts as
   before. It prints a line for each deletion and a summary, and leaves every other item and
   context untouched.
9. `dataset:live` covers the full load: load, a second load that creates nothing, reset, and load
   again. It checks each step's counts, and the tree, items, and references the last load leaves.
   Then it waits until every loaded item reads ingest `completed`. A terminal state other than
   `completed` fails the run and names the item, and so does running out of time. The timeout has
   a generous default that the caller can override.
10. The root's check runs the go-elemental gates on the Go module: build, vet, gofmt, fix, tidy,
    `test -race`, and golangci-lint. The Go toolchain and golangci-lint are pinned with the root's
    tools, and currency covers the module's requirements.
11. The dataset note (its commands and what this task adds) and the capability map in the context
    README describe the load and the reset as built.

**Test seams**

- The Go command, through `go test` against go-web-sdk's `upload.Handler` over its in-memory
  store. The tests cover a multi-chunk upload, the 200 and 201 answers, a refusal, and the
  media-type table: the dataset's 12 extensions (pdf, jpg, heic, one, msg, zip, mp4, ogg, mkv,
  docx, pptx, xlsx) plus the Text and Unrouted fallbacks.
- `dataset tree load|reset` and `dataset:live`, through the shell tests. The curl stub is extended
  to list items with paging, to compute record sha256s from the bytes actually posted, to delete
  items, and to place references. The uploader is stubbed too, so no shell test needs Go or a live
  Mikoshi.

**Slices**

1. **The upload command.** The root's Go module and command: Behaviors 1, 2, and 10, with their Go
   tests. The check passes with the Go gates.
2. **Items and references load.** Behaviors 3–7, with the stub extended and the uploader
   stubbable. A load against the stub creates every item and reference, and a second load creates
   nothing.
3. **Reset deletes the dataset's items.** Behavior 8, with a test that seeds a live file's item the
   way the presenter would add it.
4. **The live proof.** Behavior 9 and the notes for Behavior 11. With the root stack running
   (`stack:mikoshi`, pulled `image/v0.1.0`), `dataset:live` passes with ingest on and every loaded
   item `completed`. If a file can't reach `completed`, BUILD escalates.
5. **Review of the share, tour, and authored lists.** With the dataset ingested, compare the tour,
   share, and authored-record lists with what Mikoshi shows. Any change goes into the definition
   and its records, and afterwards the check and `dataset:live` both pass again.

**Out of scope**

- Any change to capstone-mikoshi or capstone-bunrei. Mikoshi's image stays at `image/v0.1.0`.
- The live files and live steps the presenter makes in the web client.
- A record's `annotates` link, which a Mikoshi record doesn't keep.
- Fetching missing files from within the load.
- Measuring ingest time, and the presentation itself.

**Door**

Two-way. The work is root-only and untagged, with no Release line. The scripts, the Go command, its
dependencies (go-web-sdk v0.20.0, docproc v0.12.0), and the notes can all change in a later task.
The one effect the architect can't take back is in a running Mikoshi: a load or reset there deletes
the items that match the dataset's identities exactly, and nothing else.

## Progress

slices 4/5 committed · standards — · spec — · editor —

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
- demo-load: the load skips the live files; files upload one per run through a draft-16 Go
  command, a root Go module (`cmd/`, `flag`) on go-web-sdk's `upload.Client`. Rejected: draft-16
  in bash and curl; go-cli-sdk, whose command graph a single verb leaves empty.
- demo-load: `tree load` loads items, records named `<id>.json`, and references after the
  contexts; it and `tree reset` (which also deletes matching items) match by type, name, and
  sha256.
- demo-load: `dataset:live` covers the full load and waits for every item's ingest `completed`;
  the share, tour, and authored list review is a slice after the first ingested load. Tests extend
  the curl stub and run `go test` on `upload.Handler`.
- demo-load: an upload's Content-Type is docproc v0.12.0's `route` Kind mapped by the command's
  table (the extension inside ZIP and OLE2, `text/plain` for Text, `application/octet-stream` for
  Unrouted). Rejected: gabriel-vasile/mimetype, a second detector that can disagree with Bunrei's
  routing; `net/http.DetectContentType`, 6 of the dataset's 12 types; an extension table.
- demo-load: `tree reset` also deletes the live files' items, by exact type, name, and sha256.
- demo-load: `tree load` refuses before any upload when a file is missing from the cache, naming
  `dataset source fetch`; it never fetches.
- demo-load: the root's Go module runs the go-elemental check gates under the root's currency.

## Pending edits

- coordinator · roadmap/shared-secrets-lint.toml: add capstone-bunrei, capstone-mikoshi, and
  capstone-data-intelligence to its repos, which each carry a copy of the secrets lint.
- architecture · `standards/go-elemental/principles/release-and-ci.md`, containers: an image is
  self-contained, building every artifact it embeds inside its own Dockerfile.
- coordinator · roadmap/capstone.data-intelligence.showcase.toml: `mikoshi-image`'s summary and
  proof name Mikoshi on 127.0.0.1:5000 (not 8080) and Bunrei on 3000.
- coordinator · roadmap/capstone.data-intelligence.showcase.toml: narrow the goal's `repos` to
  `["capstone-data-intelligence"]`; its remaining tasks touch only the root.
- coordinator · roadmap/docproc-backlog.toml: a `route` function giving a media type from a Kind
  and extension, so the root's `demo-load` table moves into docproc.
- coordinator · roadmap/web-client-backlog.toml: web-app-sdk's `upload.ts` sends no Content-Type
  when the browser gives a file no type, and go-web-sdk's `upload.Handler` then refuses it
  (likely for `.one`, `.msg`, `.heic` added in Mikoshi's client).
