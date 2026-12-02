---
theme:
  name: terminal-dark
  override:
    default:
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
      center: "Data Intelligence"
      right: "{current_slide} / {total_slides}"
---

<!-- jump_to_middle -->

<!-- font_size: 3 -->

<!-- alignment: center -->

<span style="color: green">Data Intelligence</span>

<!-- font_size: 2 -->

Standardize, interoperate, and found an agentic software factory

<!-- new_lines: 1 -->

Jaime Still

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Orientation</span>

<!-- font_size: 1 -->

Part 1

<!-- end_slide -->

A tech demo, not a product
===

<!-- new_lines: 2 -->

<!-- font_size: 2 -->

<!-- list_item_newlines: 2 -->

* **The capstone illustrates an argument.** Two services, a web client, and a gateway, built to show it working end to end.
* **Mikoshi's client is the window, not the product.** What matters is how the layers beneath it were standardized and composed.
* **Scope is chosen for the point.** Auth was left out on purpose: the subject is signal flow, and Athena's auth strategy stands.

<!--
speaker_note: |
  Frame it before anything else: what follows is a working illustration, not a roadmap item.
  Work on the capstone started on Friday 27 November (history.md, section 4).
  Auth is out of scope by design (context/presentation.md, "The rules").
-->

<!-- end_slide -->

The argument
===

<!-- new_lines: 1 -->

<!-- font_size: 2 -->

> Standardize at the level with the **greatest impact**. Build capabilities that **interoperate** against those standards. That is the foundation of an **agentic software factory**.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/thesis.png)

<!--
speaker_note: |
  The three steps are the whole talk. Part 2 shows the capabilities, Part 3 the factory they
  found, and Part 4 how an existing system adopts the approach layer by layer.
-->

<!-- end_slide -->

The illustration: getting the data out of the files
===

<!-- new_lines: 2 -->

<!-- font_size: 2 -->

<!-- list_item_newlines: 2 -->

* **The problem.** An organization's knowledge sits in binary files on a share: documents, scans, mail, images, audio, and video.
* **The capability.** Two services turn those files into a searchable store, and a chat agent reasons over it within bounds a person sets.
* **The tour.** Next, its layers one at a time, from the system as a whole down to the shared libraries.

<!--
speaker_note: |
  Source: the progress page's opening (capstone.data-intelligence engineering reference, 2 December).
  Keep it short; the system slide that follows carries the detail.
-->

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Elemental Architecture</span>

<!-- font_size: 1 -->

Part 2

<!-- end_slide -->

The system
===

<!-- font_size: 2 -->

Calls go over HTTP, results come back as events, and every model call goes through one gateway.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/system.png)

<!--
speaker_note: |
  Mikoshi is the system of record; Bunrei turns a file into text, chunks, and vectors.
  Bunrei never knows who called it, so another consumer can use it the same way.
  Mikoshi follows each job's events instead of polling.
  Both run in one local compose stack from their published images (progress page, 2 December).
-->

<!-- end_slide -->

The client
===

<!-- font_size: 2 -->

Web-native: the browser's own standards, four in-house packages, and Lit. No framework ecosystem, no virtual DOM.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:80%](assets/client.png)

<!--
speaker_note: |
  Mikoshi's web/package.json declares five runtime dependencies: web-app-sdk, web-components,
  web-foundation, and web-icons, each pinned to a git tag, plus lit 3.3.3.
  Six of the client's seven routes are built; the signal-flow view is still a placeholder (progress page, 2 December).
  The selected context lives in the URL, so a link or a reload opens the same view.
-->

<!-- end_slide -->

Torii: one routing point for every model
===

<!-- font_size: 2 -->

One keyed endpoint: the key sets the priority, and the cloud takes overflow when a local host can't answer.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:92%](assets/torii.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

Under full bulk load, an interactive request's first token came in 0.5–2.5 s while bulk waited 16.6–21.9 s.

<!--
speaker_note: |
  Timings: ai-hosting docs/gateway.md, "Priority" (agent row, two measured requests per class).
  Priority applies on the agent and vision rows; embedding has no cloud fallback.
  A second host per alias is a gateway feature waiting on hardware: today each alias has one host,
  and Torii hasn't exercised it. Don't say it runs.
  In the local stack both services present the root's one bulk key; Mikoshi's interactive key
  arrives with the mikoshi-service task.
-->

<!-- end_slide -->

The chat agent
===

<!-- font_size: 2 -->

A loop with tools, approvals, sessions, and sub-agents: a feature on its way to becoming a library.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/agent.png)

<!--
speaker_note: |
  The tools see only the session's context. Search is hybrid: one ranking on words, one on
  meaning, merged, and scoped to the context before either runs.
  Crossing into another context takes a recorded approval, and a sub-agent's answer is saved
  in the target context with its origin.
  The loop lives in Mikoshi's sdk/agent, its imports held to go-ai and the standard library, so it
  can move out. It is graduating; it is not a library yet.
-->

<!-- end_slide -->

Ingest survives a killed replica
===

<!-- font_size: 2 -->

Kill a Bunrei replica mid-job, and the job finishes anyway: redelivery, the cache, the checkpoint, and the manifest check.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:72%](assets/recovery.png)

<!-- alignment: center -->

The path is built into both services. Killing a replica on stage is scripted for the acceptance run.

<!--
speaker_note: |
  Bunrei docs/configuration.md: up to 5 deliveries per job, a 30 s ack wait, and a checkpoint every 100 messages.
  Bunrei docs/events.md: the completed event's manifest tallies every attempt's batches.
  Mikoshi de-duplicates batches and counts the content ingested only when its tally matches.
  Not yet shown end to end: a second replica needs a compose change that the acceptance task owns
  (resources.md, "What the capstone can show").
-->

<!-- end_slide -->

The libraries
===

<!-- font_size: 2 -->

Two thin services over a shared stack: when a service needed something, it went into a library.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/libraries.png)

<!--
speaker_note: |
  64 library release tags were cut from 27 November to 2 December, against 297 before the capstone
  began (history.md, section 4). Most went to go-messaging, docinfer, and docproc.
  go-database, go-storage, and sqlate carried the capstone with no release.
  The agent loop is drawn dotted: it graduates into go-ai later.
-->

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Agentic Software Factory</span>

<!-- font_size: 1 -->

Part 3

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Monolithic vs Elemental</span>

<!-- font_size: 1 -->

Part 4

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Demonstrations</span>

<!-- font_size: 1 -->

Part 5

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Questions</span>
