// system: the system in one picture, in layers. The workbench serves its own web client and calls
// the document processor over HTTP. Beneath both, shared libraries released by version: the web
// packages the client is built from, the capability libraries (docproc, docinfer, go-ai), the SDKs
// (go-web-sdk, go-core), and the infrastructure libraries, each over one shared service on which
// every service owns its own database, streams, and buckets. go-ai sends every model call to the
// model gateway.
#import "design/sv2.typ": *
#show: canvas

#let S = 1.5
#let W = 190pt * S
#let lib(pos, accent, glyph, name, what, ref) = sys(pos, accent, glyph, name, fn: what, ref: ref, w: W, size: S)
#let down(a, b, x, ya, yb, ..args) = edge((x, ya), (x, yb), "-|>", snap-to: (a, b), ..args)
#diagram(
  spacing: (2.6 * tokens.space-between-shapes, 1.9 * tokens.space-between-shapes),
  mark-scale: 130%,

  sys((0, 0), role.client, "\u{F0AC}", "Web client",
    fn: "embedded in the workbench",
    body: [context tree · search · chat], ref: <web>, w: W, size: S),
  sys((1, 0), role.std, "\u{F1239}", "Workbench service",
    fn: "where the knowledge lives",
    body: [contexts · search · chat agent], ref: <svc>, w: W, size: S),
  scope-header((0.5, -0.55), "The workbench", accent: role.std, ref: <wbh>, size: S),
  scope((<web>, <svc>, <wbh>), ref: <wb>, accent: role.std),
  sys((3, 0), role.engine, "\u{F0C5}", "The document processor",
    fn: "bytes in, chunks and vectors out",
    body: [jobs · uploads · profiles], ref: <bun>, w: W, size: S),

  scope-header((2, 1.35), "Shared libraries · each released by version", accent: role.std, ref: <lh>, size: S),
  sys((0, 2.5), role.client, "\u{F12E}", "Web packages",
    fn: "browser standards · Lit",
    body: [App SDK · Components \ Foundation · Icons], ref: <pkgs>, w: W, size: S),
  lib((1, 2), role.engine, "\u{F0C4}", "docproc", "takes files apart", <dp>),
  lib((2, 2), role.engine, "\u{F0EB}", "docinfer", "the model stages, cached", <di>),
  lib((3, 2), role.engine, "\u{F121}", "go-ai", "one client for every model", <ai>),
  lib((1, 3), role.std, "\u{F0AC}", "go-web-sdk", "the web service's SDK", <ws>),
  lib((2, 3), role.std, "\u{F0E3}", "go-core", "config · lifecycle · events", <core>),
  lib((1, 4), role.std, "\u{F1C0}", "go-database · sqlate", "pool · migrations · SQL", <gdb>),
  lib((2, 4), role.std, "\u{F0E7}", "go-messaging", "outbox · inbox · reactors", <gmsg>),
  lib((3, 4), role.std, "\u{F07C}", "go-storage", "one object-store contract", <gst>),
  scope((<lh>, <pkgs>, <dp>, <di>, <ai>, <ws>, <core>, <gdb>, <gmsg>, <gst>), ref: <libs>, accent: role.std),

  sys((4, 0), role.gateway, "\u{F0E8}", "The model gateway",
    fn: "agentgateway",
    body: [agent · vision \ audio · embedding], ref: <gw>, w: 160pt * S, size: S),

  scope-header((1.5, 5.25), "Shared services", accent: role.infra,
    sub: "each service owns its own", ref: <sh>, size: S, gap: 6pt),
  sys((1, 6), role.infra, "\u{F1C0}", "Database server",
    fn: "a database per service", ref: <db>, w: W, size: S),
  sys((2, 6), role.cloud, "\u{F0E7}", "Event stream",
    fn: "CloudEvents · streams per service", ref: <nats>, w: W, size: S),
  sys((3, 6), role.infra, "\u{F07C}", "Blob storage",
    fn: "buckets per service", ref: <blob>, w: W, size: S),
  scope((<sh>, <db>, <nats>, <blob>), ref: <shared>, accent: role.infra),

  flow(<web>, <svc>, label: "HTTP", size: S),
  flow(<svc>, <bun>, label: "HTTP · submit a file", size: S),
  edge(<web>, <pkgs>, "-|>", stroke: e-aux),
  down(<svc>, <libs>, 1, 0, 1.35, stroke: e-aux),
  down(<bun>, <libs>, 3, 0, 1.35, stroke: e-aux),
  edge(<ai>, <gw>, "-|>", corner: "-|", stroke: e-req,
    label: ilabel("every model call", size: S), label-pos: 0.75, label-side: left,
    label-fill: palette.surface, label-sep: tokens.label-sep),
  edge(<gdb>, <db>, "-|>", stroke: e-aux),
  edge(<gmsg>, <nats>, "-|>", stroke: e-aux),
  edge(<gst>, <blob>, "-|>", stroke: e-aux),
)
