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

<!-- new_lines: 1 -->

<!-- font_size: 2 -->

> Standardize at the level with the **greatest impact**. Build capabilities that **interoperate** against those standards. That is the foundation of an **agentic software factory**.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/thesis.png)

<!-- end_slide -->

The illustration: getting the data out of the files
===

<!-- new_lines: 2 -->

<!-- font_size: 2 -->

<!-- list_item_newlines: 2 -->

* **The problem.** An organization's knowledge sits in binary files on a share: documents, scans, mail, images, audio, and video.
* **The capability.** Two services turn those files into a searchable store, and a chat agent reasons over it within bounds a person sets.
* **The tour.** Next, its layers one at a time, from the system as a whole down to the shared libraries.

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

Each service owns its data. Only HTTP calls and standard events cross between them, so each is built and shipped on its own.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/system.png)

<!-- end_slide -->

The client
===

<!-- font_size: 2 -->

Browser standards, not a framework, so there's nothing to migrate when frameworks churn.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:80%](assets/client.png)

<!-- end_slide -->

The model gateway: one door for every model
===

<!-- font_size: 2 -->

One open standard for every model call, so local and cloud models are interchangeable.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:92%](assets/gateway.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

Under full bulk load on the agent model, an interactive request began answering in 0.5–2.5 s while bulk waited 16.6–21.9 s.

<!-- end_slide -->

The chat agent
===

<!-- font_size: 2 -->

One model client and one rule per tool, allow, ask, or deny, so the loop can leave the workbench to serve any capability. Its search merges words and meaning.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/agent.png)

<!-- end_slide -->

Built so a job survives a killed replica
===

<!-- font_size: 2 -->

Each job is a stream of standard events, so another replica can finish a killed one's job, and the tally is checked before it counts.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:72%](assets/recovery.png)

<!-- alignment: center -->

The recovery path is built into both services. Showing it live waits on a second replica, which the acceptance task adds.

<!-- end_slide -->

The libraries
===

<!-- font_size: 2 -->

One library per concern, built to shared standards and released by version, so every service shares it instead of rebuilding it.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/libraries.png)

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Agentic Software Factory</span>

<!-- font_size: 2 -->

Part 3

<!-- end_slide -->

The groundwork came first
===

<!-- font_size: 2 -->

150 days of workflow, libraries, principles, and spikes, before the first capstone commit.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/groundwork.png)

<!-- end_slide -->

Spikes graduate into libraries and standards
===

<!-- font_size: 2 -->

Each spike answers one question. A proven answer sinks to the lowest level at which it is generic.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:90%](assets/graduation.png)

<!-- end_slide -->

Lessons learned became the workflow
===

<!-- font_size: 2 -->

Each time the workflow failed, the fix went into how it runs: fewer stops, reviewers kept apart, rules turned into checks.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/factory.png)

<!-- end_slide -->

Layers are the edges of an agent's work
===

<!-- font_size: 2 -->

An agent works inside one layer. Standards and releases flow down; findings and decisions flow back up.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:80%](assets/edges.png)

<!-- end_slide -->

The capstone repositories: under a week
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

![image:width:88%](assets/shapes.png)

<!-- end_slide -->

Every model call through one door
===

<!-- font_size: 2 -->

Athena's chat and ingest become two keyed consumers of the gateway: chat is served first while ingest runs, and the GPU layout leaves the application.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/routing.png)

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

![image:width:95%](assets/consumers.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

A new embedding model is built beside the one in use, and takes over when it is ready.

<!-- end_slide -->


Chat that can act
===

<!-- font_size: 2 -->

The loop sits outside the application, so Athena's chat gains tools, approvals, and every feature the harness layer evolves over time: skills, commands, MCP.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/athena-chat.png)

<!-- end_slide -->

An adoption path that strengthens Athena
===

<!-- font_size: 2 -->

Six steps, each shipping and reversible on its own. Auth stays Athena's, and so does its strategy.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:88%](assets/adoption.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

A proposal, with a design review with the Athena team first.

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Demonstrations</span>

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Where Elemental Architecture Leads</span>

<!-- font_size: 2 -->

Part 5

<!-- end_slide -->

What one capability builds, the next inherits
===

<!-- font_size: 2 -->

A new capability starts from the service template with every library pinned. Both services you just saw started that way.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:88%](assets/inherit.png)

<!-- end_slide -->

From agent loop to agent harness
===

<!-- font_size: 2 -->

The loop behind the chat you just saw is written to leave the workbench. A harness is where it leads, and every feature a harness evolves, skills, commands, and MCP, would reach each capability that uses it.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:92%](assets/harness.png)

<!-- alignment: center -->

A direction: the loop is graduating, and the harness experiment is planned.

<!-- end_slide -->

Every fact has one owner
===

<!-- font_size: 2 -->

Authoritative data platforms, layered and interoperable: each owns its facts, and only queries, commands, and events cross a boundary.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/ownership.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

A direction: both services keep this rule today; the standard for every domain is planned.

<!-- end_slide -->

The argument, and where it leads
===

<!-- new_lines: 1 -->

<!-- font_size: 2 -->

<!-- column_layout: [1, 1] -->

<!-- column: 0 -->

<span style="color: green">**Shown**</span>

<!-- list_item_newlines: 2 -->

* **Standardize where it has the greatest impact.** Shared libraries and one gateway, under both services you saw.
* **Build capabilities that interoperate.** Two services that meet only through calls and events.
* **That is the foundation of an agentic software factory.** The capstone repositories in under a week, on 150 days of groundwork.

<!-- column: 1 -->

<span style="color: green">**Next**</span>

<!-- list_item_newlines: 2 -->

* **The acceptance run.** The full corpus, measured.
* **The agent loop graduates.** Toward a library.
* **The gateway across hosts.** It waits on hardware.
* **Athena's path is a proposal.** A design review comes first.
* **Data platforms are a direction.** The standard is planned.

<!-- reset_layout -->

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Questions</span>
