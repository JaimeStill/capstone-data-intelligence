# goal · capstone.data-intelligence.showcase

- **State:** building
- **Task:** mikoshi-image
- **Branch:** mikoshi-image

## Tasks

1. [x] bunrei-notes
2. [x] event-sequence-notes
3. [x] bunrei-service
4. [x] bunrei-image
5. [ ] mikoshi-image
6. [ ] demo-load
7. [ ] presentation
8. [ ] mikoshi-service
9. [ ] acceptance

## Task brief · mikoshi-image

**Problem**

Mikoshi publishes no image, so the root stack can only reach a Mikoshi run on the host from a
checkout of main. Ingest proofs, `demo-load`, and the presentation all depend on that hand-run
process, and on the state of another goal's working tree.

**Behaviors**
1. Mikoshi's Dockerfile is self-contained:
   - Its stages build the web client (node and pnpm) and then the server, with the client
     embedded.
   - It runs on `debian:13.8-slim` as non-root uid 10001 from `/app`, on port 8080.
   - Only the base configuration is baked in.
   - The build context is an allowlist that excludes `secrets.json`, `node_modules` and `dist`.
2. Mikoshi's currency reports every pin in that Dockerfile, and its upgrade moves them.
3. Mikoshi's `image` tier builds the image and runs it against Mikoshi's own compose stack. It
   passes when `/readyz` answers 200 and `/` serves the client shell. CI runs it on push to main.
4. Pushing an `image/v*` tag on capstone-mikoshi:
   - builds the image for linux/amd64;
   - pushes `ghcr.io/jaimestill/capstone-mikoshi` tagged `<version>`, `<major>.<minor>`, and
     `latest` (not on a prerelease);
   - cuts a GitHub release from that version's section of the image changelog.

   Runs for the same tag are serialized. Every action is pinned to an exact version that
   currency reports.
5. The package is public: an anonymous pull of `0.1.0` succeeds.
6. The root's Mikoshi builds from a Dockerfile of its own:
   - Its `FROM` pins the published tag, and the root's currency reports that pin against GHCR.
   - Its `ENV` lines point Mikoshi at the stack's PostgreSQL (database and role `mikoshi`),
     SeaweedFS, NATS (events, ingest queue, Bunrei stream), Bunrei's API, and the gateway.
   - It carries the readiness HEALTHCHECK with the convention's timings.
7. `stack:mikoshi` starts the stack with Bunrei and Mikoshi:
   - Mikoshi waits until Bunrei is healthy.
   - Mikoshi is published on `127.0.0.1:${MIKOSHI_PORT:-5000}`, and Bunrei moves to
     `127.0.0.1:${BUNREI_PORT:-3000}`, clear of their dev runtimes on loopback; the scripts and
     notes that name Bunrei's port follow.
   - Mikoshi is given the root's `AI_GATEWAY_TOKEN` for its embedding and agent token.

   `stack:up` and `stack:bunrei` still leave Mikoshi out.
8. After `stack:reset` and then `stack:mikoshi`, Mikoshi reports ready from the pulled image and
   serves its web client, with no source build.
9. Against that Mikoshi, with no Mikoshi run on the host, `ingest:live` ends `completed` and
   `dataset:live` passes. The stack note describes the compose Mikoshi in place of the
   host-run recipe, which it keeps only for Mikoshi development.

**Test seams**
- Mikoshi's `image` tier.
- The root's compose tests: the Mikoshi service, its profile, and its settings.
- `ingest:live` and `dataset:live` against the running stack.

**Slices**
1. capstone-mikoshi image:
   - the Dockerfile and `.dockerignore`;
   - the Dockerfile's pins under currency and upgrade;
   - `image:build`, the `image` tier, and the CI job.

   The check passes.
2. capstone-mikoshi release: `image/v*` in `release.yml`, `image/CHANGELOG.md` at 0.1.0, and the
   image docs. The check passes. BUILD then escalates to merge capstone-mikoshi and push
   `image/v0.1.0` ahead of SHIP (the one-way door), and to make the package public.
3. The root's Mikoshi from the published image, built once `image/v0.1.0` releases:
   - its Dockerfile, the `mikoshi` profile, and `stack:mikoshi` with the key grant;
   - Bunrei's published port moved to 3000;
   - the compose tests and the stack note;
   - the live proof (behaviors 8 and 9).

**Out of scope**
- arm64.
- The TLS/HTTP2 ingress and the interactive key (`mikoshi-service`).
- `demo-load`.
- Mikoshi's dev-stack Bunrei (`.mikoshi` `bunrei-dev`).
- Image releases from later `.mikoshi` tasks.

**Door**

One-way: the `image/v0.1.0` tag and the public GHCR package. Everything else is two-way.

**Release**

capstone-mikoshi `image/v0.1.0`.

## Progress

slices 2/3 committed · standards — · spec — · editor —
- plan: slices 1–2 build first; BUILD escalates after slice 2 to merge capstone-mikoshi and
  push `image/v0.1.0` ahead of SHIP (the one-way door).
- redirect, during slice 1: the root stack publishes Bunrei on 3000 and Mikoshi on 5000, to
  avoid their dev runtimes on loopback; behavior 7 and slice 3 take it.
- escalation, after slice 2: standards-review capstone-mikoshi, merge it, and push `image/v0.1.0`
  ahead of SHIP? yes.
- capstone-mikoshi: standards a6f5f7c, 560dea4; #34 merged (8c73a5c), main green with the image
  job; `image/v0.1.0` released, package public, anonymous pull of `0.1.0` returns 200.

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
- mikoshi-image: Mikoshi's image tags as `image/v*`; a plain `vX.Y.Z` would release the Go
  module. Images are self-contained: a node stage inside the Dockerfile builds the web client.
  Rejected: copying a prebuilt `web/dist`.
- mikoshi-image: the root's Mikoshi runs under its own `mikoshi` profile through `stack:mikoshi`,
  which also starts Bunrei, its settings as `ENV` in `compose/mikoshi/Dockerfile`, whose `FROM`
  pins the image.
- mikoshi-image: the root's bulk `AI_GATEWAY_TOKEN` serves Mikoshi's search and chat; the
  interactive key waits for `mikoshi-service`, since `hosting key issue` writes only
  `AI_GATEWAY_TOKEN`.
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

## Pending edits

- coordinator · roadmap/shared-secrets-lint.toml: add capstone-bunrei, capstone-mikoshi, and
  capstone-data-intelligence to its repos, which each carry a copy of the secrets lint.
- architecture · `standards/go-elemental/principles/release-and-ci.md`, containers: an image is
  self-contained, building every artifact it embeds inside its own Dockerfile.
- coordinator · roadmap/capstone.data-intelligence.showcase.toml: `mikoshi-image`'s summary and
  proof name Mikoshi on 127.0.0.1:5000 (not 8080) and Bunrei on 3000.
