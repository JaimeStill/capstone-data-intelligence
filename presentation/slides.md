---
theme:
  name: terminal-dark
  override:
    default:
      margin:
        percent: 4
      colors:
        background: "1f1f28"
        foreground: "dcd7ba"
    slide_title:
      font_size: 3
    code:
      alignment: left
      minimum_size: 48
      minimum_margin:
        percent: 4
    footer:
      style: template
      center: "Elemental Architecture"
      right: "{current_slide} / {total_slides}"
---

<!-- jump_to_middle -->

<!-- font_size: 3 -->

<!-- alignment: center -->

<span style="color: green">Elemental Architecture</span>

<!-- font_size: 2 -->

How standardized layers build an agentic software factory

<!-- new_lines: 1 -->

Jaime Still

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Orientation</span>

<!-- font_size: 2 -->

Part 1

<!-- end_slide -->

A tech demo, not a product
===

<!-- new_lines: 4 -->

<!-- font_size: 3 -->

<!-- list_item_newlines: 3 -->

* **The task.** I was tasked with decoupling document ingestion and inference out of Athena, into reusable layers of their own. Auth stays out of scope, so the focus stays on those layers.
* **The strategy.** This presentation illustrates an architecture strategy: standard components, layered into two services, a web client, and a gateway.
* **The workbench.** The application is a workbench: a place to exercise the architecture underneath and watch it work.

<!-- end_slide -->

The strategy
===

<!-- new_lines: 2 -->

![image:width:100%](assets/thesis.png)

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Anatomy of an Elemental System</span>

<!-- font_size: 2 -->

Part 2

<!-- end_slide -->

The system
===

<!-- font_size: 2 -->

Each service owns its data; only HTTP calls and standard events cross between them. Beneath both, shared libraries, each released by version.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/system.png)

<!-- end_slide -->

Queries, commands, and events
===

<!-- font_size: 2 -->

Queries read and commands change state; every change is announced as an event. An event can trigger another service's command, so work chains across the platform without any service calling another to report progress.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/events.png)

<!-- end_slide -->

The client
===

<!-- font_size: 2 -->

Browser standards, not a framework: less technical debt, a smaller supply-chain surface, and full control over how applications look and behave as the standards evolve.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/client.png)

<!-- end_slide -->

The model gateway: one door for every model
===

<!-- font_size: 2 -->

Every model call routes between the go-ai model client library and the model gateway in one open standard, so local and cloud models are interchangeable.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/gateway.png)

<!-- end_slide -->

The chat agent
===

<!-- font_size: 2 -->

One rule per tool, allow, ask, or deny, keeps a person in control of every action. Its search merges words and meaning into one ranking.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/agent.png)

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Agentic Software Factory</span>

<!-- font_size: 2 -->

Part 3

<!-- end_slide -->

The foundation was laid first
===

<!-- font_size: 2 -->

Spent the first 150 days meticulously crafting the workflow, libraries, principles, and spikes from the ground up. The deconstructed system was built from this foundation.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/groundwork.png)

<!-- end_slide -->

Spikes graduate into libraries and standards
===

<!-- font_size: 2 -->

Each spike answers one question. A proven answer sinks to the lowest level at which it is generic.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/graduation.png)

<!-- end_slide -->

The factory emerged over time
===

<!-- font_size: 2 -->

Work shifted from an agent assisting a developer to rigorous architecture and requirements planning, one verified step at a time. It isn't perfect, but it improves with every task.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/factory.png)

<!-- end_slide -->

Layers are the edges of an agent's work
===

<!-- font_size: 2 -->

An agent starts inside one layer with one focused context, not the whole architecture. When designing an update or troubleshooting an issue, it traverses up and down the stack only as far as the work needs.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/edges.png)

<!-- end_slide -->

Three repositories in under a week
===

<!-- new_lines: 1 -->

<!-- font_size: 2 -->

<!-- list_item_newlines: 2 -->

* **Built on the groundwork.** Three repositories, created in the same minute on 27 November.
* **Day one.** Six foundation tasks: three shared contracts, the local stack, and the demo dataset among them, by mid-afternoon.
* **Gaps went down a layer.** When a service needed something, a library gained it: 64 library releases in six days.
* **Running, not finished.** Both services run from published images with live ingest; the acceptance run is still ahead.

<!-- end_slide -->

One task, six repositories, two hours
===

<!-- font_size: 2 -->

The demo load found three defects. One task fixed each in its library, carried the fixes through the document processor's image and the root in order, and proved it live.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/ingestfixes.png)

<!-- end_slide -->


<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">From Monolithic to Elemental</span>

<!-- font_size: 2 -->

Part 4

<!-- end_slide -->

Two shapes of one capability
===

<!-- font_size: 2 -->

In a monolith, ingest, search, and chat share one codebase and one release. Elemental puts each concern at its own layer, and Athena can take them up one at a time.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/shapes.png)

<!-- end_slide -->

Every model call through one door
===

<!-- font_size: 2 -->

Athena's chat and ingest become two keyed consumers of the gateway: chat is served first while ingest runs, and the GPU layout leaves the application.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/routing.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

Athena's model client already speaks the protocol the gateway serves: step one needs keys and an address, not code.

<!-- end_slide -->

Ingest as a service anyone can call
===

<!-- font_size: 2 -->

The document processor never knows its caller. Athena would be its second consumer, beside the workbench, and keep its own data and access rules.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/consumers.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

A new embedding model is built beside the one in use, and takes over when it is ready.

<!-- end_slide -->


Chat that can act
===

<!-- font_size: 2 -->

The agent loop is built into the workbench and slated to promote into go-ai, so Athena's chat could gain tools, approvals, and every feature the harness layer evolves over time: skills, commands, MCP.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/athena-chat.png)

<!-- end_slide -->

An adoption path that strengthens Athena
===

<!-- font_size: 2 -->

Six steps, each shipping and reversible on its own. Auth stays Athena's, and so does its strategy.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/adoption.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

A proposal, with a design review with the Athena team first.

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Demonstrations</span>

<!-- end_slide -->

Where Elemental Architecture leads
===

<!-- new_lines: 2 -->

<!-- font_size: 3 -->

<!-- list_item_newlines: 3 -->

* **Proven: every new capability inherits.** It starts from the service template with every library pinned, the way both services you just saw started.
* **Next: the agent loop becomes a harness.** It promotes into go-ai once its API is fleshed out; MCP then brings in data from remote systems, and every capability built on go-ai gains what the harness gains.
* **A direction: every fact has one owner.** Authoritative data platforms, layered and interoperable: each owns its facts, and only queries, commands, and events cross a boundary.

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Questions</span>
