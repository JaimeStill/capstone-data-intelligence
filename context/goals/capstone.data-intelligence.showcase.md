# goal · capstone.data-intelligence.showcase

- **State:** building
- **Task:** bunrei-image
- **Branch:** bunrei-image

## Tasks

1. [x] bunrei-notes
2. [x] event-sequence-notes
3. [x] bunrei-service
4. [ ] bunrei-image
5. [ ] demo-load
6. [ ] presentation
7. [ ] mikoshi-service
8. [ ] acceptance

## Task brief · bunrei-image

**Problem**

Bunrei's image is built from a git context every time a stack starts it, and is published nowhere.
So Mikoshi's dev stack can't run Bunrei cheaply, and ingest stays off in local dev. The root stack
also runs two PostgreSQL servers for two databases.

**Behaviors**
1. Pushing an `image/v*` tag on capstone-bunrei runs its one release workflow, routed by tag
   prefix. The workflow:
   - builds the Dockerfile for linux/amd64;
   - pushes `ghcr.io/jaimestill/capstone-bunrei` tagged `<version>`, `<major>.<minor>`, and
     `latest` (not on a prerelease);
   - cuts a GitHub release from that version's section of the image changelog.

   `client/v*` tags release as before. Runs for the same tag are serialized.
2. Every action in the workflow is pinned to an exact version that capstone-bunrei's currency
   reports.
3. The published package is public: an anonymous pull of `0.1.0` succeeds.
4. The root's Bunrei service builds from a Dockerfile of its own. Its `FROM` pins the published
   tag, and it carries the readiness HEALTHCHECK. The git-context pin and its currency and upgrade
   handling are gone. The root's currency reports the image against GHCR's tags.
5. The root stack runs one PostgreSQL server (5439) holding databases `bunrei` and `mikoshi`, each
   with its own role, created on an empty volume. Bunrei connects to `bunrei`. The smoke test,
   dataset-live script, and stack note name the shared server.
6. After `stack:reset` then `stack:bunrei`, Bunrei reports ready from the pulled image, with no
   source build.
7. With a host-run Mikoshi on the root stack's overrides (5439, database `mikoshi`), `ingest:live`
   passes: an item's ingest ends `completed`.
8. At SHIP, the Mikoshi agent receives `.mikoshi` `bunrei-dev`'s integration details, naming the
   published tag.

**Test seams**
- The root's compose tests: the Bunrei service's build, the profile, and the shared server's
  databases.
- `ingest:live` against the running stack.

**Slices**
1. capstone-bunrei upgrade: the currency command exits 0 (go-messaging v0.9.0 with postgres
   v0.7.0, age 1.4.0, claude-plugins 0.26.0, mise-action v5.5.0, seaweedfs 4.56), and the check
   passes.
2. Root upgrade: currency exits 0 (age 1.4.0, claude-plugins 0.26.0, uv 0.13.12), and the check
   passes.
3. The image release: tag routing in `release.yml`, the image changelog, and pinned actions. The
   check passes.
4. Root shared PostgreSQL: one server with two databases, and the tests, scripts, and stack note
   moved to it.
5. The root's Bunrei from the published image (after `image/v0.1.0` releases): its Dockerfile,
   HEALTHCHECK, currency, tests, and the live proof (behaviors 6–7).

**Out of scope**

arm64; Mikoshi's dev stack (`.mikoshi` `bunrei-dev`); Mikoshi in compose (`mikoshi-service`);
`demo-load`; the shared-services architecture page (a retro).

**Door**

One-way: the `image/v0.1.0` tag and the public GHCR package. Everything else is two-way.

**Release**

capstone-bunrei `image/v0.1.0`.

## Progress

slices 5/5 committed · standards ✓ (bunrei: none; root 06d18bd, bbf0dd5, fdf64f4) · spec ✓ no
gaps · editor ✓
- plan: slices 1–4 build first; BUILD escalates before slice 5 to merge capstone-bunrei and
  push `image/v0.1.0` ahead of SHIP (the one-way door).
- escalation, before slice 5: merge capstone-bunrei and push `image/v0.1.0` ahead of SHIP? yes.
- capstone-bunrei: #22 merged (f4395d4), main green; `image/v0.1.0` released, package public,
  anonymous pull of `0.1.0` returns 200.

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
- bunrei-service: the ingest proof is the root's live script through a host-run Mikoshi. Rejected:
  Mikoshi's own live Bunrei test, which runs against Mikoshi's stack, not the root's.
- bunrei-image: the root stack runs one PostgreSQL server, `postgres` (5439), whose init script
  creates roles and databases `bunrei` and `mikoshi`. Role `mikoshi` is a superuser because
  pgvector 0.8.7 doesn't mark `vector` trusted and Mikoshi's migrator creates it. Rejected: the
  init script creating `vector`, which makes the stack create an extension and is unproven
  against sqlate's `ALTER EXTENSION`.
- bunrei-image: the root's Bunrei builds from the published image, pinned only by the `FROM` of
  `compose/bunrei/Dockerfile`, which currency's `FROM` scan reports against GHCR's tags.
  Rejected: the git build context, which compiled Bunrei from source on each stack build.
- demo-load: the load skips the live files; files upload through a draft-16 Go command on
  go-web-sdk's `upload.Client` (rejected: draft-16 in bash and curl); `tree reset` also deletes
  the items matching definition entries.

## Pending edits

- coordinator · roadmap/shared-secrets-lint.toml: add capstone-bunrei, capstone-mikoshi, and
  capstone-data-intelligence to its repos, which each carry a copy of the secrets lint.
