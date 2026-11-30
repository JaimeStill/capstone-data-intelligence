# goal · capstone.data-intelligence.showcase

- **State:** idle
- **Task:** none
- **Branch:** none

## Tasks

1. [x] bunrei-notes
2. [x] event-sequence-notes
3. [x] bunrei-service
4. [ ] demo-load
5. [ ] presentation
6. [ ] mikoshi-service
7. [ ] acceptance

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
- bunrei-service: Bunrei's image builds from a git context pinned to a capstone-bunrei commit,
  which currency reports against `main`'s head. Rejected: a context floating on `main` (rolling
  currency: every version explicit, every commit reproducible).
- bunrei-service: the root holds its own bulk Torii key, consumer `capstone-data-intelligence`.
  Rejected: a copy of Bunrei's `bunrei` key.
- bunrei-service: falsified: the brief's `MIKOSHI_BUNREI_BASE_URL=http://127.0.0.1:8081`. Mikoshi
  needs Bunrei's `/api` root, `http://127.0.0.1:8081/api`; the bare port left ingest `pending`.
- bunrei-service: the ingest proof is the root's live script through a host-run Mikoshi. Rejected:
  Mikoshi's own live Bunrei test, which runs against Mikoshi's stack, not the root's.
- demo-load: the load skips the live files; files upload through a draft-16 Go command on
  go-web-sdk's `upload.Client` (rejected: draft-16 in bash and curl); `tree reset` also deletes
  the items matching definition entries.

## Pending edits

- coordinator · roadmap/shared-secrets-lint.toml: add capstone-bunrei, capstone-mikoshi, and
  capstone-data-intelligence to its repos, which each carry a copy of the secrets lint.
