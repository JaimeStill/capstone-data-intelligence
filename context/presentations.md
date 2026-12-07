# Presentation standards

The rules a technical talk is written to, drawn from two terminal decks built with presenterm,
Typst, and resvg: how it is framed, how it is structured, how its figures and slides are laid
out, the tooling that builds it, and how it is reviewed. Each deck's own rules, sources, and live
dependencies stay in that deck's note; [`presentation.md`](presentation.md) is this repository's.

Assumes a deck in Markdown presented in a terminal, with diagrams compiled from source and
rasterized, since the presenter shows raster images only.

## Framing

- **A title names the method, never grades it.** No word in it invites comparison with the
  audience's own systems: "Intelligent" gave way to "Elemental Architecture". A section title
  avoids contest framing too: "Monolithic vs Elemental" became "From Monolithic to Elemental".
- **Role names on slides, never codenames.** A system is the model gateway or the document
  processor, on slides, figures, and the file names a slide shows. The deck's sources file keeps
  the mapping for questions.
- **Speak in the audience's terms.** No project jargon or internal shorthand appears on a slide
  or figure: no codenames, "capstone", "argument", "the root", or "keyed consumers". A
  coordination repository is not drawn as an architecture layer.
- **No possessives on a slide or figure:** no "our", "my", or "we". Write "local hardware", not
  "our own hardware".
- **No claim goes past its evidence.** A direction is labelled a direction and anchored in built
  work. A feature that waits on hardware or on graduation says so. A number names its source in
  the deck's sources file.
- **Another team's material appears as patterns only**, never its internals. The talk is never a
  competition with the system it proposes to change, and a proposal to that team says a review
  with them comes first.
- **Points the audience asked for emerge from the slides.** They are never listed as a checklist.
- **Technical detail stays light.** Jargon gives way to what a thing does ("search index", not
  "embedding space").

## Structure

- **Each part answers one question**, and its title says what the part does without repeating
  the deck's title.
- **A tour slide makes one claim with one figure.** The claim answers what standard the layer is
  built against and what that buys.
- **A slide's title states the principle the slide shows** ("Fix the cause, not the symptom"),
  and the body says what the title can't.
- **Tour top-down for a leadership audience**, starting from what they can see. One map shows
  every layer at once, the shared foundation included, and each following slide zooms into one
  layer of it.
- **Plant early what a later part pays off.** One sentence is enough.
- **Order a forward-looking part from most proven to least.**
- **A vision is one picture, not a list**, and the sources file marks it as a vision, not work
  done.
- **End on the future, not on the demo.** The closing restates the argument against what was
  shown, names what comes next at its real state, and ends on the ask; then questions, or the
  references.
- **Live demonstrations get an unnumbered divider** between the parts.
- **A part of more than one slide opens on a divider**: its title centred at the largest size,
  the part label beneath at the middle size. A single closing slide follows without one.
- **A slide earns its place.** A slide that repeats another's point, or strays from the talk's
  topic, is folded into another or removed, not reworded.

## Figures

- **A figure is drawn from source on the deck's one design**, never pasted as a screenshot. A
  figure redrawn from elsewhere takes that original as its spec.
- **The SV-2 grammar.** A system is an outlined block: a title, a one-line function, and a short
  body under a rule. Each kind of system has one accent, locked for the whole deck. A scope (a
  host, a network, an owner) is a dashed enclosure with a header above it. A request is a solid
  edge, a response or auxiliary flow a subtle one, and an overflow a dashed one in its target's
  accent. A proposed flow is dashed and a flow that is not yet built is dotted, each in one style
  for the deck.
- **One canvas for every figure.** The design sets the page, text, and background once, and each
  figure draws on it.
- **The canvas is dark and matches the terminal's background**, so a figure has no visible frame.
- **A figure fills the slide.** It is rendered wide, and its layout and type are sized for the
  slide, not for a page: a figure that reads small is re-laid out at larger type, not shrunk.
- **A figure fits both the export grid and the presenting terminal.** Its proportions suit the
  slide's free space, its text reads at slide size, its arrowheads stay modest, and nested groups
  get padding.
- **Edges follow what each system does**, not where its box sits. One traced path, numbered and
  in a single highlight colour, can carry a story without extra text.
- **Every edge gets room.** It runs straight, with a clear visible run between boxes, and enters a
  box at its side or centre, never at a corner.
- **The slide margin limits a figure's size, not the PNG's width.** Raising the render width
  changes nothing once the margin caps the image; narrow the margin instead.

## Layout

- **Body text at the middle size, titles at the largest.** A caption under a figure drops to the
  base size.
- **A text slide fills the slide.** Its text is sized and spaced to fill it, not left
  top-heavy.
- **Lists are bold-led and spaced.** Each item opens with a bold phrase, and items are separated
  by blank lines.
- **Grids are symmetric**: two by two, or equal columns. Side-by-side snippets share one font
  size.
- **No line wraps.** A line that wraps is shortened, or its row is split into independent rows.
- **A live snippet has a captured fallback**: a recorded run of every snippet sits beside the
  deck, refreshed when the snippets change.
- **No speaker notes:** the slides carry the talk, and `presentation/sources.md` keeps each
  claim's source.
- **Close on questions or references.** References are full URLs, grouped by topic, at a size
  that reads from the back of the room.

## Tooling

- **`render`, `present`, and `export` are distinct tasks.** Neither `present` nor `export`
  renders; they show what `render` last wrote.
- **Export on a fixed grid** from a config file, so the export runs without a terminal and is the
  same everywhere. The grid matches the presenting terminal, so an export and its overflow check
  show what the audience sees; presenting itself uses the live terminal size. A self-contained
  HTML file is the shared form.
- **Check overflow by eye on a PDF export.** The presenter's overflow validation doesn't fire in
  export mode.
- **The theme states its background and foreground.** A theme that leaves them unset fails PDF
  export.
- **Pin the deck's tools** (presenterm, typst, resvg) and keep them under rolling currency.
- **Exports aren't committed.** `export` rebuilds them from the committed sources.
- **The rendered PNGs are committed**, so the deck's Markdown shows its figures wherever it is read.
  A change to a figure's source commits its new render with it. The intermediate SVGs aren't
  committed.
- **A live snippet reads its endpoints and keys from the environment**, never from the slide, and
  never prints a key.

## Process

- **Number slides as the footer numbers them**, dividers included.
- **Review one slide at a time.** Each pass over a slide is one commit, named for the slide and
  what changed ("Slide 3: re-layout hosting diagram to fill the slide").
- **A deck-wide decision is its own commit**, in the deck's terms: a retitle, a naming rule, a
  change to the tasks.
- **A commit message records the decisions behind it**: what was folded, cut, or relabelled,
  and why, so a later pass doesn't reopen them.
