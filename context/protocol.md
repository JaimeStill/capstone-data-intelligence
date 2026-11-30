# Bunrei's protocol

Bunrei's protocol is the Queries and Commands that Mikoshi and other callers send Bunrei, and the
types they exchange. It states only what Bunrei and its callers rely on. It takes its shapes from
docproc's Bunrei draft at
[fab8e70](https://github.com/standards-lab/docproc/blob/fab8e70fe0a85f08cbfdffc738944bcf63f58117/context/bunrei.md),
except where this note settles otherwise. The [`upload`](upload.md) note covers the resumable
upload, and the [`events`](events.md) note the job's events.

## Transport

Queries and Commands go over HTTP, served through go-web-sdk's base module. NATS carries only
Events, which [`events`](events.md) covers. A refusal is an RFC 9457 problem, go-web-sdk's
[`Problem`](https://github.com/standards-lab/go-web-sdk/blob/v0.20.0/problem.go#L24).
go-web-sdk mints no type URIs. Bunrei's own refusals take the types under
`urn:standards-lab:bunrei:problem:`, which the `client` module's
[package documentation](https://github.com/JaimeStill/capstone-bunrei/blob/client/v0.4.0/client/doc.go)
lists with their sentinels; the upload keeps go-web-sdk's and the draft's types
([`upload.md`](upload.md)).

## The client module

Bunrei's nested `client` module holds the types Bunrei and its callers exchange, and a Go `Client`
with one method per Query and Command, each taking a `context.Context`. Bunrei imports none of its
callers.

The
[package documentation](https://github.com/JaimeStill/capstone-bunrei/blob/client/v0.4.0/client/doc.go)
at `client/v0.4.0` lists the module's types, its Commands and Queries with their routes, the job's
event types and extension attributes, and the problem types. Its
[changelog](https://github.com/JaimeStill/capstone-bunrei/blob/client/v0.4.0/client/CHANGELOG.md)
lists what each `client` tag added and the docinfer, docproc, and go-web-sdk versions it requires.
The types' JSON is their wire shape at the client's wire version, `1`, the one in
`urn:standards-lab:bunrei:client:1`, which Bunrei's events name ([`events.md`](events.md), "Data
schema").

The module carries docinfer's
[`Extract`](https://github.com/standards-lab/docinfer/blob/v0.7.0/capability.go#L147) as each
extract, its [`Profile`](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go#L53) as
a profile's resolved pipeline, and its
[`Done`](https://github.com/standards-lab/docinfer/blob/v0.7.0/job/job.go#L258) as an attempt's
entry in the manifest, all at v0.7.0.

A job covers one input and is the unit of retry. Its ID is a UUIDv7. `Job.SHA256` is the input
content's SHA-256 in lowercase hex. `Name` is the document's file name, from Submit's `Name` or
the upload's `Content-Disposition`. `Manifest` is set once the job completes.
[`events.md`](events.md), "The manifest", defines what it counts and how a consumer checks it.

The module also holds the prompt override Commands and Queries, which the package documentation
lists and Bunrei's
[prompt overrides](https://github.com/JaimeStill/capstone-bunrei/blob/5b7a01c9c941dae4508aef9c88d3e9db9a02c0a9/docs/prompt-overrides.md)
page describes.

## Commands

- **Submit** takes a whole document, its file name and media type, a profile, the optional
  extracts, and the caller's idempotency ID. It returns the job, queued, once the input is
  durable. A retried Submit with the same ID returns the first job. A document past the
  small-document limit is refused with a 413 problem and goes through the upload instead. A
  structured record is Submit content with the media type `application/json`; it has no Command
  of its own.
- **CompleteUpload** takes a completed upload, a profile, and the optional extracts, and returns
  the job, queued. It is Bunrei's one upload Command. The [`upload`](upload.md) note covers the
  upload itself, including its offset, which a client reads from the upload's own HEAD.
- **CancelJob** takes a job's ID and requests its cancellation. It returns nothing but an error;
  the outcome is read through GetJob. The job ends `cancelled` unless it has already ended.
- The prompt override Commands store, change, delete, activate, and deactivate overrides
  ("Profiles and extraction").

## Queries

- **GetJob** takes a job's ID and returns its `Job`.
- **GetOutput** takes the SHA-256 of an output a job's event names and streams that content. An
  event carries an output's SHA-256, never the content.
- **ListProfiles** returns each profile Bunrei serves, with its resolved docinfer `Profile`.
- The prompt override Queries read the stored overrides and the prompt a profile sends for a
  stage now.

## Settings

The small-document limit, which is the largest document Submit takes, and the upload's chunk size
are Bunrei settings, each 4 MiB by default. The default is a starting point that measured
performance tunes.

## Profiles and extraction

A request names a versioned processing profile from Bunrei's configuration, never a model. Each
profile resolves to a docinfer pipeline, and ListProfiles returns that pipeline's `Profile`.

A stage's prompt is its instructions, a blank line, and its specification. A profile's vision
and transcription instructions in Bunrei's configuration are defaults, and an active prompt
override replaces them, per profile and per stage: the stages are `vision` and `transcription`,
and each pair has at most one active override. The specification is fixed per profile and stage
in configuration, and no override replaces it, nor the sampling
([configuration](https://github.com/JaimeStill/capstone-bunrei/blob/5b7a01c9c941dae4508aef9c88d3e9db9a02c0a9/docs/configuration.md#profiles)).
Each attempt of a job uses the overrides active when that attempt starts, so a profile's name
doesn't fix its prompts. Once an attempt's start has resolved an override, the override no longer
changes: its Update and Delete are refused with a 409
([prompt overrides](https://github.com/JaimeStill/capstone-bunrei/blob/5b7a01c9c941dae4508aef9c88d3e9db9a02c0a9/docs/prompt-overrides.md#resolution-at-attempt-start)).
A consumer that needs the prompts an attempt ran reads the resolved `Profile` in that attempt's
`bunrei.job.started` ([`events.md`](events.md), "Bunrei's job types").

Submit and CompleteUpload each take three optional extracts, each a docinfer `Extract`: one runs
per source, once on each output text, image description, and transcript, never on metadata; one
runs once over the document's whole text; and one runs over a video's timeline, which orders its
frames' descriptions and its transcript by source time. The extracts are the caller's, per
request, and no prompt override replaces them. Bunrei refuses extracts that together marshal past
256 KiB, so the `queued` event that carries them stays within NATS's 1 MB `max_payload`.
`.bunrei` `api` and `.mikoshi` `ingest` read the shapes these scopes produce.

## What a batch lacks

A result batch carries neither its input content's SHA-256 nor the producing profile
([`chunks.md`](chunks.md), "Fields" and "Space and chunker"). A consumer takes the SHA-256, the
versioned profile name, and the file name from the `Job`. It takes the resolved `Profile`, which
names the space and the chunker, from each attempt's `bunrei.job.started`
([`events.md`](events.md), "Bunrei's job types").

## What the protocol leaves out

Bunrei's routes and wire encoding, its stores, and the implementation are Bunrei's own; the
`client`
[changelog](https://github.com/JaimeStill/capstone-bunrei/blob/client/v0.4.0/client/CHANGELOG.md)
carries the release versions. Live sources, read as they arrive, are not part of the protocol.

## Ownership

`.bunrei` `state` created the `client` module with the job types, and `.bunrei` `api` completed
and released it and built Bunrei's routes against this note; its client tests are the note's
executable proof. Bunrei keeps an upload as PostgreSQL rows over chunks in blob storage, a store
of its own, and go-web-sdk's `uploadtest` proves it ([`upload.md`](upload.md), "Ownership"). A
change to the protocol reaches:

- `.bunrei`: `state`, `document-extraction`, `api`, `profiles`, `prompts`, and `event-stream`.
- `.mikoshi`: `upload`, `browser-upload`, `items`, `agent-prompt`, `ingest`, and `admin-overlay`.
- `.foundation`: [`events`](events.md), whose `started` carries the resolved `Profile`.
- `.showcase`: `presentation`.
