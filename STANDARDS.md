# capstone-data-intelligence standards

The judgement calls the standards-reviewer applies to capstone-data-intelligence, beyond what
`mise run check` enforces. Each is one line; the architecture pages hold the reasoning.

- A contract note (`chunks`, `protocol`, `events`) states what both services rely on and nothing either keeps to itself; a change to one names every task it reaches.
- `architecture/principles/context-architecture.md`: the README, `context/`, and `docs/`.
- `architecture/principles/agent-separation.md`: the agent area, the agent profile in `mise.agent.toml`, and the Claude settings' `env`.
- `architecture/principles/comments.md`: every comment in the stack's files and scripts.
- `architecture/standards/go-elemental/principles/release-and-ci.md`: the check's Go gates, looping over `GO_MODULES`.
- `architecture/standards/go-elemental/principles/tests-and-docs.md`: the black-box unit tier under `<pkg>/test/`.
- `architecture/standards/go-elemental/principles/dependencies.md`: the Go module's requirements, go-web-sdk and docproc.
