# The presentation

The `.showcase` `presentation` and `demonstrations` tasks build a 30–40 minute leadership talk,
framed as a tech demo. The capstone and Mikoshi's web client illustrate a deeper argument and
aren't products: standardize at the level with the greatest impact, build capabilities that
interoperate against those standards, and that is the foundation of an agentic software factory.
This note holds the deck's outline, the rules it is written to, and what the live run depends on.

## The outline

1. **Orientation.** The thesis, and the framing: a tech demo, not a vertical slice.
2. **Elemental Architecture.** A 5–6 slide tour of the capstone's layers: the system, the
   web-native client, the chat agent and its sub-agents, search, ingest and processing, events, and
   the libraries. The recovery scenario (a Bunrei replica killed mid-job) appears as a diagram.
3. **Agentic Software Factory.** How the standards, spikes, and libraries came together; the
   lessons learned and applied; layer boundaries as edges for agents' context and signal flow; the
   capstone repositories built in under a week on that groundwork; and one fix carried across
   libraries, a service, and the root in a single task.
4. **Monolithic vs Elemental.** How Athena, and future capabilities, adopt the approach layer by
   layer to grow stronger.
5. **Demonstrations.** A divider that `presentation` leaves and `demonstrations` fills.

## The rules

- Leadership's points emerge from the sections, and no slide lists them as a checklist. Those
  points: the agentic capability decoupled from Athena, one routing point to local and cloud
  models, reusable features standardized at each layer, and the start of an agent harness.
- No claim goes past its evidence:
  - spreading one model alias's load across hosts is a gateway feature that waits on hardware;
  - the agent loop is going through graduation toward a library;
  - "under a week" means the capstone repositories, on the groundwork before them.
- The talk isn't a competition with Athena. Auth was left out of the capstone on purpose, and
  Athena's strategy stands.
- Athena appears at the level of patterns only. No slide or speaker note cites its file paths,
  internal metrics, contributor figures, or security internals: this repository is public and
  Athena's is not.
- Technical detail stays light throughout.

## Sources

- **[Research: history](../presentation/research/history.md)** and
  **[Research: resources](../presentation/research/resources.md)**: the dated, cited facts the
  slides use.
- **The Athena dossier**: kept locally in the gitignored `.agent/research/athena.md`.
- **The [progress page](https://claude.ai/artifact/Sn4MG7bakjZJu7wYKtUnV1)**: each of its figures
  is the spec for the deck's redraw, as Typst and Fletcher on open-inference-stack's SV-2 design.

## What the live run depends on

These facts are for `demonstrations`, which pins Mikoshi's image, scripts the beats, captures each
one in rehearsal as a backup slide, and runs the full rehearsal.

- **Ingest time.** From a clean stack (`stack:reset`, then `dataset:live`), the load's ingest
  finishes in about 15 minutes; one measured run took 892 seconds.
- **The live files' ingest.** Mikoshi keeps a deleted item's ingest record for up to 24 hours,
  until its orphan reclaimer runs. Within a day of a rehearsal, a live file added in the client
  reads `completed` at once and shows no ingest. Only `stack:reset` brings back a visible live
  ingest.
- **The tour's scan.** `old_scans-70` is a page of an 1890s moral-reform journal, which a broad
  live search may surface.
- **The leaflets' OCR.** The Korea leaflet ingests as a description of its scene, with no OCR
  text. The Iraq leaflet is the strong OCR example.
