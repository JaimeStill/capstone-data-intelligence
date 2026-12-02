# The presentation

The `.showcase` `presentation` and `demonstrations` tasks build a 30–40 minute leadership talk,
framed as a tech demo. The capstone and Mikoshi's web client illustrate a deeper argument and
aren't products: standardize at the level with the greatest impact, build capabilities that
interoperate against those standards, and that is the foundation of an agentic software factory.
This note holds the rules the deck is written to, its sources, and what the live run depends on.

## The deck

[`presentation/slides.md`](../presentation/slides.md), "Elemental Architecture", is a presenterm
deck in five parts: Orientation, Anatomy of an Elemental System, Agentic Software Factory, From
Monolithic to Elemental, an unnumbered Demonstrations divider that `demonstrations` fills, and
Part 5, Where Elemental Architecture Leads, then Questions. Each figure is a Typst and Fletcher
diagram in `presentation/assets/`, drawn on the deck's copy of open-inference-stack's SV-2 design
in `presentation/assets/design/`. The deck has no speaker notes:
[`presentation/sources.md`](../presentation/sources.md) keeps the source behind each slide's
claims, and the mapping from role names to codenames. The mise tasks `render`, `present`, and
`export` draw the figures, present the deck, and export it to HTML; the root's
[`mise.toml`](../mise.toml) describes each.

## The rules

The general rules are in [`presentations.md`](presentations.md); these are the deck's own.

- Leadership's points emerge from the sections, and no slide lists them as a checklist. Those
  points: the agentic capability decoupled from Athena, one routing point to local and cloud
  models, reusable features standardized at each layer, and the start of an agent harness.
- No claim goes past its evidence:
  - spreading one model alias's load across hosts is a gateway feature that waits on hardware;
  - the agent loop is going through graduation toward a library;
  - "under a week" means the capstone repositories, on the groundwork before them.
- The talk isn't a competition with Athena. Auth was left out of the capstone on purpose, and
  Athena's strategy stands.
- Athena appears at the level of patterns only. No slide or source entry cites its file paths,
  internal metrics, contributor figures, or security internals: this repository is public and
  Athena's is not.
- Technical detail stays light throughout.

## Sources

- **[Research: history](../presentation/research/history.md)** and
  **[Research: resources](../presentation/research/resources.md)**: the dated, cited facts the
  slides use.
- **The Athena dossier**: kept locally in the gitignored `.agent/research/athena.md`.
- **The [progress page](https://claude.ai/artifact/Sn4MG7bakjZJu7wYKtUnV1)**: each of its figures
  is the spec for the deck's redraw of it.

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
