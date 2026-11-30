# The event protocol

The event protocol is the events Bunrei and Mikoshi publish: their envelope and lineage,
Bunrei's job events, and the manifest that proves a job's results arrived whole. It states only
what Bunrei, Mikoshi, and the browser rely on. The envelope is go-core's
[`event`](https://github.com/standards-lab/go-core/blob/v0.13.0/event/doc.go) at v0.13.0, and the
data are the shapes of [docproc v0.11.0](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/shapes.go)
and [docinfer v0.7.0](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go).
[`protocol.md`](protocol.md) holds the Queries and Commands and the `Manifest` type.

## Envelope

Every event is a CloudEvents 1.0 event in binary content mode, a go-core
[`Event`](https://github.com/standards-lab/go-core/blob/v0.13.0/event/event.go#L18) mapped by
[`Encode`](https://github.com/standards-lab/go-core/blob/v0.13.0/event/codec.go#L22) and
[`Decode`](https://github.com/standards-lab/go-core/blob/v0.13.0/event/codec.go#L56).

- `id` is a UUIDv7.
- `source` is the service, `bunrei` or `mikoshi`, never a replica's.
- `subject`, on a job's event, is the job's ID.
- `datacontenttype`, on an event with data, is `application/json`.

Consumers de-duplicate on `source` and `id`. A resumed attempt replays content under new event
IDs, so a consumer also de-duplicates content on `source` and docproc's part ID
([job events](https://github.com/JaimeStill/capstone-bunrei/blob/5b7a01c9c941dae4508aef9c88d3e9db9a02c0a9/docs/events.md)).

## Lineage and layer

Every event carries `correlationid`, the flow it belongs to, and `causationid`, the `id` of the
event that caused it, both from the CloudEvents
[correlation extension](https://github.com/cloudevents/spec/blob/5391e18c64aafafddcf7ba078e40e07d48352fb1/cloudevents/extensions/correlation.md).
Its `layer` names the layer that produced it: `mikoshi` on Mikoshi's, and on Bunrei's as
"Bunrei's job types" gives each.

A job's events carry its ID as `correlationid`. Each type's `causationid` traces a citation back
to the source bytes:

- `started` is caused by the job's `queued`.
- A part's own event is caused by its parent's, the input's by its attempt's `started`.
- An output, warning, or inference is caused by its part's own event.
- `batch`, `checkpoint`, `completed`, and `attempt.failed` are caused by their attempt's `started`.
- `failed` is caused by the job's last `started`, or has no `causationid` when the job never
  started.
- `cancelled` is caused by `cancel_requested`.
- `queued` and `cancel_requested`, which Commands cause, carry no `causationid`.

A part's event ID is minted per attempt, so an event a part caused can name a part event never
appended. A part's lineage is docproc's `Part.ID` and `Part.Parent`
([job events](https://github.com/JaimeStill/capstone-bunrei/blob/5b7a01c9c941dae4508aef9c88d3e9db9a02c0a9/docs/events.md)).
docproc yields a part's own event after its outputs, warnings, and the parts found in it
([`dispatch.Event`](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/dispatch.go#L82)),
so a `causationid` can name a later event, and a consumer resolves it by ID, never by order.

## The job sequence

Every job event carries `jobsequence`, a Bunrei extension: its sequence on the job's
subject, gap-free, as a plain decimal from 1. The CloudEvents
[`sequence`](https://github.com/cloudevents/spec/blob/5391e18c64aafafddcf7ba078e40e07d48352fb1/cloudevents/extensions/sequence.md)
extension isn't used: its values compare as strings within the one `source` every job shares.

## Bunrei's job types

The `client` [package documentation](https://github.com/JaimeStill/capstone-bunrei/blob/client/v0.4.0/client/doc.go)
at `client/v0.4.0` names each type, extension, and `layer` value.

| Type | Data | Layer | Package |
|---|---|---|---|
| `queued` | `Queued`: the input and its three extracts, per source, document, and timeline | `bunrei` | `client` |
| `started` | `Started` | `bunrei` | `client` |
| `part` | a part's own [`dispatch.Event`](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/dispatch.go#L82) | `docproc` | `dispatch` |
| `output` | an output's `dispatch.Event`, its [`Output`](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/stage.go#L231) set | `docproc` | `dispatch` |
| `warning` | a warning's `dispatch.Event`, its `Warning` set | `docproc` | `dispatch` |
| `inference` | [`docinfer.Inference`](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go#L100) | `docinfer` | `docinfer` |
| `batch` | [`docinfer.Batch`](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go#L133) | `docinfer` | `docinfer` |
| `checkpoint` | [`job.Checkpoint`](https://github.com/standards-lab/docinfer/blob/v0.7.0/job/job.go#L251) | `docinfer` | docinfer's `job` |
| `cancel_requested` | none | `bunrei` | `client` |
| `completed` | the `Manifest` | `bunrei` | `client` |
| `attempt.failed` | `AttemptFailed` | `bunrei` | `client` |
| `failed` | `Failed` | `bunrei` | `client` |
| `cancelled` | none | `bunrei` | `client` |

- **`started`** comes before every batch of its attempt, and its
  [`Profile`](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go#L53) names what a
  batch lacks ([`protocol.md`](protocol.md), "What a batch lacks").
- **Bunrei carries docinfer's update JSON unchanged**; docinfer's
  [`job.Done`](https://github.com/standards-lab/docinfer/blob/v0.7.0/job/job.go#L258) is no event.
- **An `inference` from a document or timeline extraction carries its
  [`scope`](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go#L102)**
  ([`protocol.md`](protocol.md), "Profiles and extraction").
- **Extraction deltas are not events**: docinfer's
  [`Progress`](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go#L127) stays in its
  request.
- **Terminal events.** `completed`, `failed`, and `cancelled` end a job; `attempt.failed` ends an
  attempt that has deliveries left.

## Metadata outputs

A metadata record is a `bunrei.job.output` whose output's `media_type` is one of docproc's four
[`metadata`](https://github.com/standards-lab/docproc/blob/v0.11.0/metadata/doc.go) media types
([`MediaOfficeMetadata` and the rest](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/shapes.go#L221)),
[`MediaMail`](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/shapes.go#L207), or
[`MediaOneNote`](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/shapes.go#L210).
A mail message's output carries
[`in_reply_to`](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/shapes.go#L173) and
[`references`](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/shapes.go#L176) in
its `meta` when the message has them.

## Data schema

`dataschema` is a URN on the wire version of the package producing the data:

- `urn:standards-lab:docproc:dispatch:1` for docproc's, under
  [`dispatch.Version`](https://github.com/standards-lab/docproc/blob/v0.11.0/dispatch/shapes.go#L23).
- `urn:standards-lab:docinfer:1` for docinfer's and its `job` package's, under
  [`docinfer.Version`](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go#L21).
- `urn:standards-lab:bunrei:client:1` for Bunrei's own, under `client`'s wire version, `1`.

A URN changes with its wire version, never with a release alone. An event without data
has no `dataschema`.

## Result batches

A `bunrei.job.batch` carries docinfer's `Batch` and two extensions, so a fold over headers alone
yields the manifest: `batchdigest`, the batch's
[`Digest()`](https://github.com/standards-lab/docinfer/blob/v0.7.0/shapes.go#L141), and
`batchchunks`, its chunk count, as a plain decimal. A batch is identified by its job and
`jobsequence`, which no attempt reuses.

A batch's marshalled JSON is capped by Bunrei's `batch_bytes`
([configuration](https://github.com/JaimeStill/capstone-bunrei/blob/5b7a01c9c941dae4508aef9c88d3e9db9a02c0a9/docs/configuration.md#profiles)),
at most 768 KiB, leaving the headers 256 KiB under NATS's 1 MB `max_payload`. A chunk that alone
passes the cap is a batch of one
([`run.go:282`](https://github.com/standards-lab/docinfer/blob/v0.7.0/run.go#L282)).

## The manifest

`completed` carries the `Manifest` ([`protocol.md`](protocol.md), "The client module"):

- Its range is every `jobsequence` from 1 through `completed`'s own.
- `Batches` counts the batch events in the range, every attempt's, and `Chunks` sums their
  `batchchunks`.
- `Digest` is the lowercase hex SHA-256 over those batches' `batchdigest` values in sequence order,
  each prefixed by its length as an 8-byte big-endian integer.
- `Attempts` has one entry per `started` in the range, in order. An entry's `Done` is its
  attempt's `job.Done`, absent when the attempt ended without one.

A consumer checks completeness by holding every sequence through `completed`'s and recomputing the
manifest over every attempt's committed batches, since a redelivery replays content. The
digest covers chunk digests, proving which texts arrived, not their vectors.

## Mikoshi's events

Mikoshi's commands emit their events as `standards-lab/context/messaging.md`, "Which commands emit
events", gives. An item's event has its id as `subject`, a content event its content's hex
SHA-256, the reset the state it resets to, a chat turn's the context of its session, a
decision its session, and the others the context they changed.

Mikoshi emits these types, each with its command: `mikoshi.context.created` (create),
`mikoshi.context.renamed` (rename), `mikoshi.context.moved` (move, optionally renaming),
`mikoshi.context.deleted` (delete, with its confirmed subtree), `mikoshi.context.item.added` and
`mikoshi.context.item.removed` (add or remove a reference), `mikoshi.item.created` and
`mikoshi.item.deleted` (create or delete an item), `mikoshi.database.reset` (the admin reset),
`mikoshi.chat.turn.committed` (an answer's committed model call), `mikoshi.chat.rule.added` and
`mikoshi.chat.rule.removed` (add or remove a tool rule), `mikoshi.chat.interaction.decided`
(decide pending calls), `mikoshi.content.batch.committed` (a committed batch),
`mikoshi.content.ingested` (a whole ingest), and `mikoshi.content.ingest.ended` (any other end).

- **A delete is one event**, on the named context or item; descendants and references raise
  none.
- **`mikoshi.item.created` covers every item type**, its data carrying the `type` and an
  analysis's `origin`: context, session, turn, model, citations, a bound analysis's target,
  approval, `subagent_session_id`, and `continues`, never prompts or arguments. Sub-agent stream
  events are SSE-only.
- **Query contexts** check each `mikoshi.context.item.added` against their filters, and **standing
  analyses** rerun on changing events whose `subject` lies in their context's subtree. A chat
  turn is activity, so they ignore it; `signal-flow`, `event-relay`, and the chat's `history` tool
  read it.
- **Content, a SHA-256 and profile, is the unit of ingest**, which items may share. A consumer
  resolves a content event to the items whose SHA-256 is its `subject`, as the chat's `history`
  scope and standing analyses do for items in scope; `signal-flow` and `items-client` read it.
- **`mikoshi.content.batch.committed`**, in the batch's transaction, has its `bunrei.job.batch`'s
  `id` as `causationid`, joining Mikoshi's lineage to the job's.
- **`mikoshi.content.ingested`** follows a `completed` whose manifest the committed batches
  match, its data carrying any media `duration`. Any other end raises
  `mikoshi.content.ingest.ended` with its `outcome`: `incomplete`, `failed`, or `cancelled`.
- **At `mikoshi.database.reset`** a consumer drops its copy of Mikoshi's data; the stream stays.

## The browser's transport

The browser reads Mikoshi's stream; Bunrei's events stay service-to-service. Mikoshi's relay,
`event-relay`, serves its JetStream stream under web-app-sdk's
[wire contract](https://github.com/standards-lab/web-app-sdk/blob/2e26e68d9d091b7950b15ea7aad14182e36d5fa7/docs/events.md#wire-contract),
writing each event's CloudEvents JSON-format document itself. Its client's
[`sseSequence`](https://github.com/standards-lab/web-app-sdk/blob/v0.3.0/dist/events/sse.d.ts#L43),
with `attempts` 10 and `delay` 2000, is an
[`EventSequence`](https://github.com/standards-lab/web-app-sdk/blob/v0.3.0/dist/events.d.ts#L84)
whose cursor is the stream sequence, so any replica resumes any read.

This settles evidence 15 against NATS over WebSocket through web-app-sdk's
[`natsSequence`](https://github.com/standards-lab/web-app-sdk/blob/v0.3.0/dist/events/nats.d.ts#L36),
which [spike-html-apps built](https://github.com/JaimeStill/spike-html-apps/blob/2883d78767970d5e33bc8607c2d3503311ae4168/context/README.md#nats-over-websocket-for-spike-ai-pipeline)
on a static NATS token in the browser and its own WebSocket listener: the relay keeps Mikoshi's
HTTP auth and port, and makes no browser a NATS client. `signal-flow` measures its extra hop.

## What the note leaves out

Stream names, retentions, consumers, and the relay's routes belong to their tasks.

## Ownership

`.bunrei` `state` created the `client` module with the job types, and `.bunrei` `api` completed
and released it. `.bunrei` `event-stream` and `.mikoshi` `ingest` build against this note, and
their tests are its executable proof. A protocol change reaches:

- `.bunrei`: `state`, `api`, `jobs`, `event-stream`, and `document-extraction`.
- `.mikoshi`: `items`, `event-extensions`, `context-events`, `ingest`, `context-chat`,
  `analyses`, `bound-analyses`, `subagent-orchestration`, `context-history`,
  `standing-analyses`, `lineage`, `signal-flow`, `event-relay`, and `items-client`.
- `.showcase`: `presentation`.
