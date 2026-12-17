# The deck's sources

The source behind each number and dated claim on the slides of [`slides.md`](slides.md), one
entry per content slide, headed by the slide's title, so the deck's claims stay traceable.

## Codenames

In the repositories and the demo's URLs: the workbench is Mikoshi, the document processor is
Bunrei. The model gateway runs agentgateway and has no codename.

## A tech demo, not a product

auth out of scope by design (context/presentation.md, "The rules").

## The strategy

the orientation brief's line on layered boundaries ([history.md](research/history.md), section 6).

## The system

the progress page, 2 December; context/protocol.md and context/events.md.

The libraries: [history.md](research/history.md), section 4 (release tags from 27 November to 2 December); both services'
go.mod (docproc, docinfer, go-ai, go-web-sdk, go-core, go-database, sqlate, go-messaging,
go-storage); each library's README for its one-line purpose.

## Queries, commands, and events

context/protocol.md, "Transport" (Queries and Commands over HTTP, Events on NATS);
standards-lab context/messaging.md, "Which commands emit events" (every state-changing command
emits one event in its transaction). The chain: context/events.md ("Bunrei's job types", "Mikoshi's events"); the
workbench's domain/ingest/messaging.go (each follow event committed with its job event's id
as causationid).

## The client

the workbench's web/package.json; the four packages' package.json files (only web-components
declares lit); Lit joining the OpenJS Foundation as an Impact Project, moving from a solely
Google-owned project: https://lit.dev/blog/2025-10-14-openjs/ (14 October 2025).

## The model gateway: one door for every model

ai-hosting docs/gateway.md, "Priority"; [resources.md](research/resources.md), "Model routing". go-ai at v0.7.0 in both
services' go.mod: the workbench builds its agent and embedding clients on it directly; the
document processor builds one client per model alias and hands them to docinfer, whose README
says it calls go-ai directly. agentgateway is hosted by the Agentic AI Foundation, part of the
Linux Foundation: https://agentgateway.dev/ and https://aaif.io/projects/.
Each alias's workstation and model: ai-hosting gateway/config.template.yaml (agent on
gb10-1, vision on gb10-2, audio on framework, embedding on framework-2) and the class profiles
classes/gb10/profile.toml (gpt-oss-120b; Gemma 4 26B A4B, NVFP4) and classes/strix-halo/profile.toml
(Gemma 4 E4B; multilingual-e5-large). go-ai's request model is the stateless subset of Open
Responses (go-ai README), sent as Chat Completions.

## The chat agent

[resources.md](research/resources.md), "Agent artifacts"; the progress page, "Hybrid search".
The workbench's sdk/agent imports only go-ai and Go's standard library; its model and query
embedding clients are go-ai (internal/app/infrastructure.go, domain.go); search fuses the two
rankings by reciprocal rank fusion (domain/search/fusion.go). The loop's promotion into go-ai once
its API is fleshed out, and MCP for remote data later: the architect, in review.

## The foundation was laid first

[history.md](research/history.md), sections 1, 6, and 7 (30 June to 27 November).

## Spikes graduate into libraries and standards

[history.md](research/history.md), sections 1 and 2; the rule is quoted from the architecture's overview.

## The factory emerged over time

[history.md](research/history.md), sections 1 and 3 (about seven stops per task under v0.15; two touches from v0.16.0,
1 to 5 October; retros routed to a design change or a check). The method: the architect, in review.

## Layers are the edges of an agent's work

[history.md](research/history.md), sections 3 (item 15) and 5; the generic layered architecture and the traversal: the
architect, in review.

## Fix the cause, not the symptom

[history.md](research/history.md), section 5 (2 December: approved 08:03, merged 10:03).

## Carve out what every service needs

the Athena dossier (patterns only: document processing and model routing built in-process); the
architect, in review (Athena stays largely as it is; features built inside it are not
reusable and set no standard beyond it).

## Startup and initialization

the root's mise.toml (`stack:reset`, `stack:mikoshi`, `dataset:live`); the dataset's definition,
dataset/dataset.json, and context/dataset.md. The ingest time: context/presentation.md, "What the
live run depends on".

## The workbench

the workbench's docs/client.md ("The layout", "The context tree", "The item view") and
web/test/browser/theme.test.ts (the theme picked in Settings, kept on reload); docs/search.md ("The
rankings and fusion").

## File uploads

the workbench's docs/client.md ("The Upload dialog", "The Stages", "The signal-flow view").

## Chat against contexts

the three prompts, as the architect scripted them. The sub-agent's ask and the saved analysis: the
workbench's docs/chat.md ("Tool rules", "Sub-agents", "Saving an analysis from the model").

## Where Elemental Architecture Leads

A vision, not a claim of work done: the architect, in review (one organization spanning
headquarters at home and elements forward across the globe; Identity Management at the centre,
with sensor platforms and weapons systems registered to it; edge networks relaying into the
enterprise network; communications serving home and forward; Geospatial into Intelligence, and
Intelligence into Athena, the organization's contextual memory; federation with other
organizational data platforms; owned, not licensed). Domains each owning their facts around one Identity: the
Identity Management Data Platform board, section 3, "Between authoritative domains".
