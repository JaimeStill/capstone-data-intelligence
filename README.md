# capstone-data-intelligence

The integration root of the data-intelligence capstone. It holds:

- the compose stack of NATS, PostgreSQL with pgvector, and SeaweedFS that Bunrei and Mikoshi run
  against, with the model gateway outside it;
- Bunrei itself, run in the stack under its own profile, and a live proof of ingest through it;
- the contracts the two services build against;
- the acceptance run over docs-corpus v0.2.0;
- the demo dataset;
- the presentation, a presenterm deck in `presentation/` with Typst diagrams, which
  `mise run render` draws and `mise run present` shows.

Its working context is [`context/README.md`](context/README.md). The stack's services, ports, and
tasks are in [`context/stack.md`](context/stack.md), and the demo dataset and its commands are in
[`context/dataset.md`](context/dataset.md).
