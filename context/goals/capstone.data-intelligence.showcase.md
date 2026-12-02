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
7. [ ] presentation
8. [ ] mikoshi-service
9. [ ] acceptance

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
- coordinator · roadmap/bunrei-backlog.toml: Bunrei's audio transcription prompt leaks into the
  transcript. The ingested transcript of Ghosts in the Machine ends with "Follow these specific
  instructions for formatting the answer: Only output the transcription, with no newlines. When
  transcribing numbers, write the digits…", and search and chat citations surface it (Bunrei
  image/v0.1.0, seen in demo-load's review).
- coordinator · roadmap/capstone.data-intelligence.showcase.toml: `presentation`'s summary opens
  with a first slice that designs the live run's analysis scenarios: the questions chat answers,
  the context layers each scenario's sub-agents take (such as one per `share` branch, or
  `exercise-quiet-harbor` against the records), and the answer each should reach; the tree changes
  only where a scenario needs it.
