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

<!--
speaker_note: |
  Five parts, with live demonstrations before the last, then questions.
-->

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Orientation</span>

<!-- font_size: 1 -->

Part 1

<!--
speaker_note: |
  First, what this talk is, and the argument it makes.
-->

<!-- end_slide -->

A tech demo, not a product
===

<!-- new_lines: 2 -->

<!-- font_size: 2 -->

<!-- list_item_newlines: 2 -->

* **The capstone illustrates an argument.** Two services, a web client, and a gateway, built to show it working end to end.
* **The workspace's client is the window, not the product.** What matters is how the layers beneath it were standardized and composed.
* **Scope is chosen for the point.** Auth was left out on purpose: the subject is the layers, and Athena's auth strategy stands.

<!--
speaker_note: |
  Before anything else, a framing. What you'll see today is a tech demo: a working illustration of
  an argument, not a product and not a roadmap item. The capstone is two services, a web client,
  and a model gateway, built so that the argument can be seen running from end to end. One of
  those services is the workspace, a web app for organizing documents and asking questions of
  them. Its client is the window we look through; what matters is how the layers underneath it
  were standardized and put together. And the scope was chosen for that point. Auth is left out on
  purpose, because the subject here is how calls and events move through the layers, and Athena's
  auth strategy stands as it is. The capability is useful, but it's here as evidence. So as we go, I'll
  keep pointing below the surface, at the layers, because that's where the argument lives.
  Sources: auth out of scope by design (context/presentation.md, "The rules").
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
  Here is the whole argument, in three steps. First, standardize at the level with the greatest
  impact, where one decision pays off for everything built on top of it. Second, build
  capabilities that interoperate against those standards, so that each one composes with the next
  instead of standing alone. Third, that combination is the foundation of an agentic software
  factory: clear standards, broken into well-layered boundaries, are what make agents useful. Part
  2 shows the capabilities, Part 3 the factory they founded, and Part 4 how an existing system,
  like Athena, can take the approach up one layer at a time. The picture reads left to right: a
  standard enables capabilities built against it, and those capabilities found the factory. Under
  each step is what the capstone shows of it. And the level with the greatest impact changes over
  time: today it's the libraries and the gateway; the last part of the talk looks at the next level.
  Sources: the orientation brief's line on layered boundaries (history.md, section 6).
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
  The illustration is a familiar problem. An organization's knowledge sits in files on a share:
  documents, scans, mail, images, audio, and video, and most of it can't be searched in any useful
  way. Two services turn those files into a searchable store, and a chat agent reasons over that
  store, within bounds that a person sets. That's the capability. Next comes the tour: the
  system's layers one at a time, from the whole picture down to the shared libraries underneath
  it. It's a problem every organization with a file share has, and it touches every layer:
  storage, processing, models, search, and a person asking questions. That makes it a good test of
  the approach. The demo dataset is a small set of files chosen to show each kind, from scanned
  pages to audio recordings and office documents.
  Sources: the progress page's opening, 2 December.
-->

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Anatomy of an Elemental System</span>

<!-- font_size: 1 -->

Part 2

<!--
speaker_note: |
  A tour of the capstone's layers, one claim and one picture at a time. For each layer, the
  question is the same: what standard is it built against, and what does that buy? In the
  repositories and the demo's URLs: the workspace is Mikoshi, the document processor is Bunrei,
  the model gateway is Torii.
-->

<!-- end_slide -->

The system
===

<!-- font_size: 2 -->

Each service owns its data. Only HTTP calls and standard events cross between them, so each is built and shipped on its own.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/system.png)

<!--
speaker_note: |
  This is the whole system in one picture. The workspace owns the knowledge: it holds the
  files, the contexts people organize them into, and the chat. The document processor does one job. It turns a file into text, chunks, and vectors, and
  it never knows who called it, so any other consumer could use it in exactly the same way. Each
  service owns its own data, and only calls and events cross between them: the workspace asks for
  work over HTTP, then follows each job's events, in the open CloudEvents format, as they happen.
  That's why the two were built side by side and ship as separate images. Every model call from
  either service goes through one model gateway. Follow the arrows: the web client talks only to
  the workspace, the workspace submits a file, the job's events come back on a durable stream, and
  each service keeps its own database.
  Sources: the progress page, 2 December; context/protocol.md and context/events.md.
-->

<!-- end_slide -->

The client
===

<!-- font_size: 2 -->

Browser standards, not a framework, so there's nothing to migrate when frameworks churn.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:80%](assets/client.png)

<!--
speaker_note: |
  The client is built against the browser's own standards: web components, plain CSS, and modules
  the browser loads directly. On top sit four of our own packages and one small third-party
  library, Lit. There's no framework to keep up with, so when the next framework arrives, there's
  nothing here to migrate; the standards underneath don't churn. Those four packages are versioned
  and released like any other library, so the next application starts from the same foundation.
  Most of the client is built; the signal-flow view is still a placeholder, and so are the item
  view's panes for versions, stages, and lineage. Because the selected context lives in the
  address bar, a link or a reload opens exactly the same view. Read the figure from the bottom up:
  the browser's standards, then Lit, then the four packages, from the visual foundation and the
  icons, through the components, to the application runtime, with the workspace's client on top.
  Sources: the workspace's web/package.json; the progress page, 2 December.
-->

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

<!--
speaker_note: |
  The model gateway is built on agentgateway, an open-source Linux Foundation project. Every model
  call goes through it, in the same open API that our model servers and the cloud provider both
  speak. So a consumer never knows whether a local host or the cloud answered: the models are
  interchangeable behind one address. Each consumer holds its own key, and the key's class,
  interactive or bulk, sets its priority. Our own hardware answers first, and the cloud takes the
  overflow only when a local host can't. The numbers at the bottom were measured: with bulk work
  saturating the hosts, an interactive request on the agent model still began answering within two
  and a half seconds. The gateway can also spread one model's load across a second host. That
  waits on hardware, and we haven't exercised it yet. On the left, the two kinds of key; in the
  middle, the gateway; on the right, local hosts first and the cloud for overflow.
  Sources: ai-hosting docs/gateway.md, "Priority"; resources.md, "Model routing".
-->

<!-- end_slide -->

The chat agent
===

<!-- font_size: 2 -->

One model client and one rule per tool, allow, ask, or deny, so the loop can leave the workspace to serve any capability. Its search merges words and meaning.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/agent.png)

<!--
speaker_note: |
  The chat agent is a loop built against two things only: the shared model client, and one rule
  for every tool call, allow, ask, or deny. An ask waits for a person to approve it, and reaching
  into another context takes a recorded approval. Because the loop depends on nothing else in the
  workspace, it's written to move out into a library that any capability can use. It's graduating;
  it isn't a library yet. Its main tool is search, and the search is hybrid. One ranking finds the
  exact words, like names and codes; the other finds meaning, so a paraphrase still matches, and
  the model behind it is multilingual. The two are merged into one list, every hit cites its
  source, and search only looks inside the session's context. Follow the figure: a person asks,
  the model asks for a tool, the rule decides, the search answers, and the results feed the next
  model call.
  Sources: resources.md, "Agent artifacts"; the progress page, "Hybrid search".
-->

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

<!--
speaker_note: |
  Ingest and processing report their progress as events, in the open CloudEvents format, on a
  durable stream. Each job of the document processor is its own stream: queued, started, then its
  parts, batches, and checkpoints, and finally a tally of everything it did. The workspace follows
  that stream instead of asking again and again, and commits each batch as it arrives. Because the
  job lives in its events, not in one process, it's built to survive failure. If a replica is
  killed in the middle of a job, the queue hands it to another, which reuses the finished model
  results, picks up from the last checkpoint, and completes. The workspace counts the content as
  ingested only when its count matches the final tally. The path is built into both services, but
  showing it live needs a second replica in the stack, and that comes with the acceptance run,
  which is still ahead. The numbered steps in the figure follow that order.
  Sources: the document processor's docs/events.md; context/events.md; resources.md, "What the capstone can show".
-->

<!-- end_slide -->

The libraries
===

<!-- font_size: 2 -->

One library per concern, built to shared standards and released by version, so every service shares it instead of rebuilding it.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/libraries.png)

<!--
speaker_note: |
  Here's the reveal. Everything above stands on these shared elements. The two services are thin:
  when a service needed something it didn't have, that capability went into a shared library,
  built to the architecture's standards and released by version, instead of staying in the
  service. You can see it in the releases: 64 library releases in the capstone's six days, on top
  of 297 before it began. Most went to messaging, document processing, and the model libraries.
  Others, like the database and storage libraries, carried the capstone with no change at all. The
  agent loop is drawn dotted because it graduates into the model library later. In the figure,
  each service's own code is the top row, and it's small. Everything below is shared: the client
  stack, the processing and model libraries, and the platform libraries. Those libraries didn't
  appear for the capstone. Where they came from is Part 3.
  Sources: history.md, section 4 (release tags from 27 November to 2 December).
-->

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Agentic Software Factory</span>

<!-- font_size: 1 -->

Part 3

<!--
speaker_note: |
  How the groundwork came together, and how agents built on it.
-->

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
  None of this started with the capstone. For 150 days before it, from the end of June, the
  groundwork came together: first the workflow, then the first libraries and principles, then a
  long research wave of spikes, and finally a wave of graduations into libraries. The workflow
  alone went through 46 releases in five months. Some of the most important libraries were only
  about two weeks old when the capstone began, and earlier research shaped all of it. The capstone
  is what that groundwork made possible. Read the timeline left to right: the workflow from the
  end of June, the first libraries and principles in August, the first spike to become a library
  in September, the software-factory redesign in October, the research wave, and the graduation
  wave just before the capstone.
  Sources: history.md, sections 1, 6, and 7 (30 June to 27 November).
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
  A spike is a small experiment that answers one question. When the answer is proven, it sinks to
  the lowest level at which it's generic: a library, a gateway, or a standard. 37 spikes ran, 31
  of them in one research wave. An answer can be corrected later, too: the engine spike picked one
  model engine, and a better one replaced it on every workstation. The parts that weren't proven
  yet, like a pipeline that a browser follows live, moved into the capstone to be proven there. On
  the left are some of the spikes and the question each one asked; on the right, what each answer
  became. The messaging spike became the events library, the model-hosting spikes became the model
  gateway, and the web spikes became a standard and its packages.
  Sources: history.md, sections 1 and 2; the rule is quoted from the architecture's overview.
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
  The workflow learned from its own failures. Early on, the architect stopped about seven times
  per task; now the architect engages twice, approving the brief and accepting the result. The
  work is reviewed twice, by reviewers kept apart, so work that follows every convention but
  builds the wrong thing can't pass on its conventions. Rules written as prose were where agents
  wrote their justifications, so those rules became checks whose failure names the fix. And when
  something goes wrong, a retro looks first for a design change that makes the mistake impossible.
  The figure follows one task through the workflow, and each stage carries the lesson it applies:
  the approved brief, an implementer working one slice at a time on the standards quoted to it,
  two separate reviews, an editor keeping the notes true, and the acceptance.
  Sources: history.md, section 3.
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
  This is why the layers matter for agents. Each layer is its own repositories, standards, and
  records, so an agent's context is one layer at a time: one repository, its standards, one slice
  of work, and the released versions of what sits below it. Standards and releases flow down.
  Findings flow back up: they queue as edits for a library's next release, and good decisions get
  promoted into principles. A boundary of ownership is an edge too: each service owns its data,
  and only calls and events cross it. On the first morning, three short contract notes let both
  services be built side by side. In the figure, the architecture sits at the top, then the
  libraries, the services, and the integration root; the dashed box is one agent's context. When
  an agent finds something wrong in a layer below, it doesn't patch it locally; it records the
  finding for that layer, and the fix ships as a release.
  Sources: history.md, sections 3 (item 15) and 5.
-->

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

<!--
speaker_note: |
  Here is what the groundwork bought. The three capstone repositories were created on the morning
  of 27 November, and by mid-afternoon the foundation's six tasks were done: the three shared
  contracts, the local stack, and the demo dataset among them. The workspace's first feature
  merged less than two hours after its repository existed, and the document processor was complete
  in about two and a half days. To be precise about the claim: under a week means the capstone
  repositories, standing on the 150 days before them. And it's running, not finished: the
  workspace has 11 of its 38 tasks to go, and the acceptance run is ahead. Over those six days the
  three repositories took more than 800 commits and 84 merged pull requests, and the gaps they
  found went into the libraries, 64 releases of them. Both services were generated from the same
  service template, so each started with the libraries already wired in.
  Sources: history.md, sections 4 and 7 (created 07:27; the foundation goal done by 15:12; first
  service PR 1 h 47 min after the repository; the workspace at 27 of 38 tasks on 2 December).
-->

<!-- end_slide -->

One task, six repositories, two hours
===

<!-- font_size: 2 -->

The demo load found three defects. One task fixed each in its library, carried the fixes through the document processor's image and the root in order, and proved it live.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:100%](assets/ingestfixes.png)

<!--
speaker_note: |
  One example shows the layers and the agents working together. Loading the demo dataset found
  three defects: a silent stretch of audio came back as the transcription instruction, a file-type
  table was kept twice, and an upload with no type was refused. One task fixed each defect in the
  library that owned it, not in the service where it showed up. It released them in order, the
  libraries first, then the document processor's image, then the root pinning them all, and
  proved it with a live load. The brief was approved just after eight in the morning, and the
  task merged at ten. The figure is that morning's timeline: three libraries tagged within four minutes of each other,
  then the model-stage library on top of the model client, then the processor's image, then the root.
  Sources: history.md, section 5 (2 December: approved 08:03, merged 10:03).
-->

<!-- end_slide -->


<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">From Monolithic to Elemental</span>

<!-- font_size: 1 -->

Part 4

<!--
speaker_note: |
  What this means for Athena.
-->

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
  Now to what this means for Athena. In a monolith, ingest, search, and chat share one codebase
  and one release, so they change and ship together. In the elemental shape, each concern sits at
  its own layer: services with their own data, libraries released by tag, and one gateway for
  every model. Athena is already moving this way, with a versioned public API and an ingest that
  runs as its own process, so this is about making it stronger, not replacing it. To be clear,
  there's no measured comparison here; the case rests on the architecture. On the left is the
  monolith: a server and an ingest process sharing internal packages built for this one
  application, with model settings carried in each process. On the right are the same concerns,
  each at its own layer.
  Sources: the Athena dossier (patterns only); history.md, section 7.
-->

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

<!--
speaker_note: |
  The first step on the path is the simplest. Athena's chat and its ingest each get their own key, chat as
  interactive and ingest as bulk. Chat is then served first even while a large ingest runs, the
  same priority we saw measured on the gateway, and deciding which model runs on which GPU stops being
  the application's job. Athena's model client already speaks the protocol the gateway serves, so this
  step needs keys and an address, not code. Where Athena leads today, with model types the gateway
  doesn't route yet, routing changed at runtime, and several cloud vendors, it keeps its own until
  the gateway catches up. In the figure, Athena's chat and ingest join the capstone's services as
  consumers of the one endpoint, each with its own key. Nothing about
  Athena's own features changes in this step, which is why it's the most reversible one on the
  path.
  Sources: the Athena dossier; ai-hosting docs/gateway.md, "Priority".
-->

<!-- end_slide -->

Ingest as a service anyone can call
===

<!-- font_size: 2 -->

The document processor never knows its caller. Athena would be its second consumer, beside the workspace, and keep its own data and access rules.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/consumers.png)

<!-- new_lines: 1 -->

<!-- alignment: center -->

A new embedding model is built beside the one in use, and takes over when it is ready.

<!--
speaker_note: |
  The document processor never knows who's calling it. The workspace is its first consumer; Athena would be the second,
  and would keep its own data, its access rules, and its search. A change of embedding model is
  built beside the one in use and takes over only when it's ready, so search never goes dark. The
  mapping records its trade-offs honestly: a little retrieval accuracy to win back, and one OCR
  safeguard given up. And the rule that keeps the processor's boundary clean, everything a caller needs
  in one client package, became an architecture-wide principle. In the figure, each consumer
  submits files and follows the job events, and the processor takes each file apart, runs the model
  stages, and sends back chunks and vectors, never knowing who asked. Each consumer still decides
  who sees what.
  Sources: context/athena.md, as suggestions to Athena; history.md, section 3 (item 15).
-->

<!-- end_slide -->


Chat that can act
===

<!-- font_size: 2 -->

The loop sits outside the application, so Athena's chat gains tools, approvals, and every feature the harness layer evolves over time: skills, commands, MCP.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:95%](assets/athena-chat.png)

<!--
speaker_note: |
  Today Athena's chat answers through a fixed retrieval path. On the agent loop, that retrieval
  becomes a search tool, and its document generators become tools the model can call, under the
  same allow, ask, and deny rules. Because the loop sits outside the
  application, what that layer gains over time, skills, commands, MCP, reaches Athena's chat
  without Athena building it. The workspace's chat already runs on this loop, and you'll see it in
  the demonstrations. The loop is still graduating out of the workspace; it isn't a library yet,
  and today's chat stays until the new surface reaches parity. In the figure, the workspace's chat
  and a proposed Athena chat each bring their own tools to the one loop, which calls models through
  one client and the gateway. That's the agentic capability, decoupled from Athena. Where the loop
  leads is Part 5.
  Sources: the Athena dossier; resources.md, "Agent artifacts".
-->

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

<!--
speaker_note: |
  Put together, the path is six steps, and each one ships, and can be reversed, on its own. It
  starts with the cheapest step, pointing Athena's model calls at the gateway, and ends with the
  largest, the web client. In between come a new search index built beside the current one, ingest
  through the document processor, one model client, and agentic chat as a new surface. Along the
  way, Athena takes up the shared libraries one package at a time, as it next touches each one,
  with the web client last. Auth stays Athena's, along with its strategy, its document product, and
  its data, and any agent search tool has to carry Athena's access rules with it. The figure numbers
  the steps in order, top row first, and the dashed box is what stays Athena's. And all of it is a
  proposal: a design review with the Athena team comes first.
  Sources: the Athena dossier; context/athena.md; history.md, section 4.
-->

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

<!-- font_size: 1 -->

Part 5

<!--
speaker_note: |
  Four steps out from what you just watched, from the most proven to the least: what the next
  capability inherits, where the agent loop leads, and who owns the data, then the argument and
  what comes next.
-->

<!-- end_slide -->

What one capability builds, the next inherits
===

<!-- font_size: 2 -->

A new capability starts from the service template with every library pinned. Both services you just saw started that way.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:88%](assets/inherit.png)

<!--
speaker_note: |
  Everything you just watched sits on these libraries. Both services were generated from the same
  service template, so each started with them already wired in: upload, events, storage,
  migrations, and the model client, pinned. When a service needed something it didn't have, the
  gap went down a layer, into a library: 64 releases in six days. So a new capability starts from
  the same template with all of it, at once. Athena takes the same libraries one at a time; that
  was Part 4. The limits are real: the libraries are still before their 1.0, the web standard is a
  draft, and hybrid search is still a pattern inside the workspace, not a library yet. Top left in
  the figure are the two running services, top right a new capability, and below them the grid of
  libraries, one per concern. That's the bet: each capability should start further ahead than the
  last one did.
  Sources: history.md, sections 4 and 7.
-->

<!-- end_slide -->

From agent loop to agent harness
===

<!-- font_size: 2 -->

The loop behind the chat you just saw is written to leave the workspace. A harness is where it leads, and every feature a harness evolves, skills, commands, and MCP, would reach each capability that uses it.

<!-- font_size: 1 -->

<!-- new_lines: 1 -->

![image:width:92%](assets/harness.png)

<!-- alignment: center -->

A direction: the loop is graduating, and the harness experiment is planned.

<!--
speaker_note: |
  The chat you just saw runs on an agent loop: tools under allow, ask, and deny rules, approvals
  recorded and resumed, sessions, and sub-agents. It's written to leave the workspace. It depends
  only on the model client and the standard library, and it's graduating toward that library. Where
  it leads is an agent harness, so that the next capability brings only its own tools. A spike has
  already answered one question: Go can drive an external harness, and resume after a hard kill.
  An experiment that takes the workspace's loop as its design input is planned, to settle where a
  harness lives. Once there is one, every feature it evolves, skills, commands, MCP, reaches each
  capability that uses it. The thin line on the right is the factory itself: its own agents run on
  an external harness today, so it has a stake in where this lands. This is a direction: none of
  it is a harness yet.
  Sources: resources.md, "Agent artifacts"; history.md, section 5.
-->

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

<!--
speaker_note: |
  The two services already keep this rule. The workspace owns its contexts, items, and chat; the
  document processor owns its jobs and their results; each has its own database. Between them
  cross only commands and queries over HTTP, and the job's events on the stream: ask, change, and
  announce. The next standard writes that rule down for every domain. Each platform owns its
  facts, and refers to another's by ID, never keeping a copy as the truth. Think of how an
  organization works: you don't put the whole organization in a single open room; you organize it
  so departments can orchestrate tasks across their boundaries. Data platforms can work the same
  way, layered and interoperable with each other. And an ownership boundary is also a clean edge
  for an agent: one platform, its facts, and its contract. On the left is the capstone today; on
  the right, the same rule one level up. This is a direction; the standard is planned.
  Sources: context/stack.md; context/protocol.md; context/events.md; history.md, section 7.
-->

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

<!--
speaker_note: |
  So, the argument, shown. We standardized where it has the greatest impact, and you saw both
  services stand on shared libraries and one gateway. We built capabilities that interoperate, and
  you saw the workspace and the document processor work together through calls and events alone.
  And that is the foundation of an agentic software factory: the capstone repositories took under a
  week, on 150 days of groundwork. What comes next stays close to the evidence. The acceptance run
  over the full corpus is still ahead. The agent loop graduates toward a library. Spreading one
  model's load across hosts waits on hardware. Athena's path is a proposal, and data platforms are a
  direction. So here's the ask: a design review with the Athena team, to test the path against
  what Athena needs, and the acceptance run, to measure what you've seen. With that, I'll take your
  questions.
  Sources: history.md, sections 4, 6, and 7; resources.md, "Model routing".
-->

<!-- end_slide -->

<!-- jump_to_middle -->

<!-- alignment: center -->

<!-- font_size: 3 -->

<span style="color: green">Questions</span>
