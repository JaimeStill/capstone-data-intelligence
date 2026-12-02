# capstone-data-intelligence context

This repository is the integration root of capstone.data-intelligence: the contracts Bunrei and
Mikoshi build against side by side, the compose stack, the demo dataset arranged as a context tree,
the acceptance run over docs-corpus v0.2.0 measured against its baseline, and the presentation and
its live demonstrations, which argue for an elemental architecture as the foundation of an agentic
software factory.

`standards-lab/context/data-intelligence.md` holds the capstone's architecture, scope, and
blocking points, and `standards-lab/docs/data-intelligence.md` its design detail. This repository
takes their working detail in as its tasks settle it. Its goals live in the coordinator's roadmap:
`capstone.data-intelligence.foundation` built the contracts, the stack, and the demo dataset, and
`capstone.data-intelligence.showcase` is active, with its record under `goals/`.

## Capability map

- **Chunk contract** (built): the records Mikoshi stores from docinfer's chunks and their embedding spaces, [`chunks.md`](chunks.md).
- **Bunrei's protocol** (built): the Queries and Commands Bunrei's callers send it, and the types they exchange, [`protocol.md`](protocol.md).
- **Resumable upload** (built): the chunked HTTP upload, resumable after a dropped connection, that Bunrei and Mikoshi serve and their clients send, [`upload.md`](upload.md).
- **Event protocol** (built): the events Bunrei and Mikoshi publish, their envelope and lineage, and the manifest that proves a job's results arrived whole, [`events.md`](events.md).
- **Compose stack** (built): the servers Bunrei and Mikoshi run against (NATS, SeaweedFS S3, and one PostgreSQL with pgvector holding a database for each), with their host ports, credentials, and tasks; Bunrei and Mikoshi, run from their published images under the `bunrei` and `mikoshi` profiles with the root's model gateway key, through which `ingest:live` proves ingest; and the recipe for running Mikoshi on the host for its development, [`stack.md`](stack.md).
- **Athena mapping** (built): Bunrei's fields onto Athena's `chunks`, its move to multilingual-e5-large, and what stays Athena's, as suggestions to Athena, [`athena.md`](athena.md).
- **Demo dataset** (built): the files, records, and context tree that the presentation loads into Mikoshi, and the `dataset` commands that fetch the files, load them with the records and references into Mikoshi, and reset the load, [`dataset.md`](dataset.md).
- **Acceptance run** (planned): `capstone.data-intelligence.showcase`, `acceptance`.
- **Presentation** (built): the presenterm deck and its Typst diagrams, the `render`, `present`, and `export` tasks, the sources behind its claims, and the rules the deck is written to, [`presentation.md`](presentation.md).
- **Presentation standards** (built): the framing, structure, figure, layout, tooling, and process rules a deck here is written to, [`presentations.md`](presentations.md).
- **Demonstrations** (planned): `capstone.data-intelligence.showcase`, `demonstrations`.
