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

The groundwork came first
===

<!-- font_size: 2 -->

150 days of workflow, libraries, principles, and spikes, before the first capstone commit.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/groundwork.png)

<!--
speaker_note: |
  Dates: history.md, section 1. 30 June to 27 November is the 150 days (section 6).
  The workflow is marathon: 46 releases, v0.1.0 to v0.26.0, in five months.
  Earlier R&D predates the 150 days and informed the design (section 7): don't claim it all
  started on 30 June.
  Several key libraries were only about two weeks old when the capstone began.
-->

<!-- end_slide -->

Spikes graduate into libraries and standards
===

<!-- font_size: 2 -->

Each spike answers one question. A proven answer sinks to the lowest level at which it is generic.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:90%](assets/graduation.png)

<!--
speaker_note: |
  The rule is quoted from the architecture's own overview (history.md, section 2).
  37 spikes in all, 31 of them in the research wave (section 1).
  An answer can be corrected later: the engine spike said llama.cpp, and vLLM superseded it.
  The AI pipeline's evented, browser-followed parts moved into the capstone still unproven.
-->

<!-- end_slide -->

Lessons learned became the workflow
===

<!-- font_size: 2 -->

Each time the workflow failed, the fix went into how it runs: fewer stops, reviewers kept apart, rules turned into checks.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/factory.png)

<!--
speaker_note: |
  Source: history.md, section 3.
  The architect engages twice per task since the software-factory redesign; before it, about
  seven stops per task.
  Standards and spec review run in separate contexts, so work that follows every convention
  but builds the wrong thing can't pass on its conventions.
  Prose rules are where agents write justifications, so rules became checks whose failure
  names the fix.
  A retro ranks a design change that makes the mistake impossible ahead of a check that catches it.
-->

<!-- end_slide -->

Layers are the edges of an agent's work
===

<!-- font_size: 2 -->

An agent works inside one layer. Standards and releases flow down; findings and decisions flow back up.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:80%](assets/edges.png)

<!--
speaker_note: |
  Source: history.md, section 5. Services take published library versions only, never a local copy.
  Findings queue as pending edits for a library's next release; Mikoshi's record holds items
  for six repositories.
  Two of Bunrei's decisions became architecture principles at sync (section 3, item 15).
  Three contract notes on the first morning let both services be built side by side.
-->

<!-- end_slide -->

The capstone repositories: under a week
===

<!-- new_lines: 1 -->

<!-- font_size: 2 -->

<!-- list_item_newlines: 2 -->

* **Built on the groundwork.** Three repositories, created in the same minute on 27 November.
* **Day one.** Six shared contracts, the compose stack, and the demo dataset, by mid-afternoon.
* **Gaps went down a layer.** When a service needed something, a library gained it: 64 library releases in six days.
* **Running, not finished.** Both services run from published images with live ingest; the acceptance run is still ahead.

<!--
speaker_note: |
  "Under a week" is the capstone repositories, on the 150 days before them. Never the whole system.
  Created 27 November, 07:27. Foundation goal: all six tasks between 07:27 and 15:12 (history.md, section 4).
  Mikoshi's first service PR merged 1 h 47 min after the repository was generated; Bunrei was
  complete in about two and a half days.
  As of 2 December: over 800 commits and 84 merged PRs across the three repositories.
  64 library release tags from 27 November on, against 297 before.
  Remaining: Mikoshi 27 of 38 tasks, the showcase 7 of 10; the 299-file acceptance run and the
  recovery scenario aren't shown end to end yet (section 7).
-->

<!-- end_slide -->

One fix, six repositories, two hours
===

<!-- font_size: 2 -->

The demo load found three defects. One task fixed each in the library it belonged to, released them in order, and proved it live.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/ingestfixes.png)

<!--
speaker_note: |
  The ingest-fixes task, 2 December (history.md, section 5; tag dates in each repository).
  The three defects: a silent audio window came back as the transcription instruction; the root
  kept its own media-type table; an upload the browser gave no type was refused.
  Each fix went into the library that owned it, not into Bunrei or the root.
  Brief approved 08:03; merged 10:03 after a live load of the demo dataset.
-->

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Monolithic vs Elemental</span>

<!-- font_size: 1 -->

Part 4

<!-- end_slide -->

Two shapes of one capability
===

<!-- font_size: 2 -->

In a monolith, ingest, search, and chat share one codebase and one release. Elemental puts each concern at its own layer, and Athena can take them up one at a time.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:88%](assets/shapes.png)

<!--
speaker_note: |
  Athena appears here as a shape, not as code (Athena dossier (local)).
  Athena is already moving this way: it has a versioned public API, and its ingest runs as its own
  process. This part is about making it stronger, not about replacing it.
  There is no measured comparison against a monolith; the case rests on the architecture and the
  Athena mapping (history.md, section 7).
-->

<!-- end_slide -->

An adoption path that strengthens Athena
===

<!-- font_size: 2 -->

Six steps, each shipping and reversible on its own. Auth stays Athena's, and so does its strategy.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:88%](assets/adoption.png)

<!--
speaker_note: |
  The order is from the Athena dossier (local): the cheapest, most reversible step first, the web
  client last.
  Steps 2 and 3 follow context/athena.md, written as suggestions to Athena: it may not adopt them,
  and a design review with the Athena team is planned.
  Auth was left out of the capstone on purpose (context/presentation.md, "The rules"). Any agent
  search tool has to carry Athena's permission-aware retrieval with it.
-->

<!-- end_slide -->

Every model call through one door
===

<!-- font_size: 2 -->

Athena's chat and ingest become two keyed consumers of Torii: chat is served first while ingest runs, and the GPU layout leaves the application.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/routing.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

Athena's model client already speaks the protocol Torii serves: step one needs keys and an address, not code.

<!--
speaker_note: |
  Athena today keeps its model routing inside each process (Athena dossier (local)).
  Torii's priority is measured: an interactive first token in 0.5–2.5 s under full bulk load, against
  16.6–21.9 s for bulk (ai-hosting docs/gateway.md, "Priority").
  Where Athena leads today: it routes OCR and rerank, which Torii has no alias for, edits its routing
  at runtime, and fails over across several cloud vendors. Those stay until Torii covers them.
  A second host per alias waits on hardware; don't say it runs.
-->

<!-- end_slide -->

Ingest as a service anyone can call
===

<!-- font_size: 2 -->

Bunrei never knows its caller. Athena would be its second consumer, beside Mikoshi, and keep its own data and access rules.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/consumers.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

A new embedding model moves blue/green: the new space fills beside the one in use, and takes over when it is ready.

<!--
speaker_note: |
  Source: context/athena.md, which maps Bunrei's fields onto Athena's chunks and moves its embedding
  model to multilingual-e5-large, as suggestions.
  Two trade-offs are recorded there: dropping the document-name header from embedded text costs
  some retrieval accuracy, expected back through a metadata source; and dropping the OCR tier loses
  its confidence gate.
  "Everything that crosses Bunrei's boundary lives in client" became an architecture principle
  (history.md, section 3, item 15).
-->

<!-- end_slide -->

Chat that can act, in any capability
===

<!-- font_size: 2 -->

The agent loop sits outside any one application: tools, approvals, sessions, and sub-agents. It is where an agent harness starts.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/harness.png)

<!--
speaker_note: |
  Athena's chat today answers through a fixed retrieval chain (Athena dossier (local)). On the loop,
  its retrieval becomes the search tool and its document generators become tools; today's chat
  stays until the new surface reaches parity.
  The loop lives in Mikoshi's sdk/agent, its imports held to go-ai and the standard library. It is
  graduating; it is not a library yet (history.md, section 5).
  spike-harness-driver found Go can drive Pi, Claude Code, or OpenCode; experiment.harness is
  planned and takes Mikoshi's loop as its design input (resources.md, "Agent artifacts").
-->

<!-- end_slide -->

What one capability builds, the next inherits
===

<!-- font_size: 2 -->

Each concern is a library, released by tag. Athena takes them up as it touches each package; a new capability starts with them.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:88%](assets/inherit.png)

<!--
speaker_note: |
  Bunrei and Mikoshi were both generated from go-web-sdk-template (history.md, section 4).
  Bunrei requires 19 workspace modules and one third-party module directly.
  Limits: the libraries are v0.x, Web Elemental is a draft, and hybrid search is still a pattern in
  Mikoshi, not a library (Athena dossier (local); history.md, section 7).
  For any existing application, the web client is the largest step, and it goes last.
-->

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
