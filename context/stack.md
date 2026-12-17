# The compose stack

The compose stack is the development infrastructure Bunrei and Mikoshi run against: NATS with
JetStream, one PostgreSQL server with pgvector holding a database for each service, and a
SeaweedFS S3 gateway. It gives each service a server to reach, and on PostgreSQL a role and an
empty database, and nothing more; each service creates what it keeps there.
[`compose.yml`](../compose.yml) includes one `compose/<service>.yml` per service, and each
service's `compose/<service>/Dockerfile` holds its pins and settings.

## Services

Each service publishes one port on 127.0.0.1, and an environment variable overrides the host port.

| Service | Host port | Override | Reached from the host at |
|---|---|---|---|
| `nats` | 4226 | `NATS_PORT` | `nats://127.0.0.1:4226` |
| `postgres` | 5439 | `POSTGRES_PORT` | `postgres://bunrei:bunrei@127.0.0.1:5439/bunrei`, `postgres://mikoshi:mikoshi@127.0.0.1:5439/mikoshi` |
| `seaweedfs` | 8335 | `SEAWEEDFS_S3_PORT` | `http://127.0.0.1:8335` |
| `bunrei` | 3000 | `BUNREI_PORT` | `http://127.0.0.1:3000` |
| `mikoshi` | 5000 | `MIKOSHI_PORT` | `http://127.0.0.1:5000` |

NATS takes no credentials. The PostgreSQL server holds database `bunrei`, owned by role `bunrei`
with password `bunrei`, and database `mikoshi`, owned by role `mikoshi` with password `mikoshi`;
[`databases.sql`](../compose/postgres/databases.sql) creates both roles and databases when the
server starts on an empty volume. Role `mikoshi` is a superuser, since Mikoshi's migrations
create the `vector` extension and pgvector does not mark it trusted; role `bunrei` is not. The
server's own superuser is `postgres`, password `postgres`. The S3 gateway takes access key
`admin`, secret `secret`. These credentials are published development values, committed in the
clear as `architecture/principles/development-secrets.md`, "What is not a secret", allows.

Each service keeps its data in a named volume: JetStream's file storage, the PostgreSQL server's
data directory, SeaweedFS's store, and Bunrei's work directory. Mikoshi mounts no volume.

## Bunrei

[`compose/bunrei.yml`](../compose/bunrei.yml) runs Bunrei under the compose profile `bunrei`, so
`stack:up` leaves it out. [`compose/bunrei/Dockerfile`](../compose/bunrei/Dockerfile) pins
capstone-bunrei's published image, `ghcr.io/jaimestill/capstone-bunrei:0.2.0`, in its `FROM`, the
only place that pin lives, and adds Bunrei's settings and a health check, so the build compiles
nothing. Bunrei reaches `nats`, `postgres`, and `seaweedfs` by service name with the published
credentials above, connecting to database `bunrei` as role `bunrei`. It starts once each of them
is healthy, and keeps `/var/lib/bunrei/work` on its own volume. It reports healthy while `/readyz`
answers 200, which the health check probes with the image's bash, since the image has no curl.

Bunrei receives `AI_GATEWAY_TOKEN` only from the environment that starts it, and only
`stack:bunrei` and `stack:mikoshi` are granted it. The root's [`fnox.toml`](../fnox.toml) holds
the root's key, which ai-hosting's `hosting key issue` issued to the consumer
`capstone-data-intelligence` in the bulk class. The file encrypts it to the root's recipients,
`laptop` and `backup`. Anyone else issues a key of their own the same way and supplies it as
`architecture/principles/development-secrets.md`, "Supplying your own values", says.

## Mikoshi

[`compose/mikoshi.yml`](../compose/mikoshi.yml) runs Mikoshi under the compose profile `mikoshi`,
so `stack:up` and `stack:bunrei` leave it out.
[`compose/mikoshi/Dockerfile`](../compose/mikoshi/Dockerfile) pins capstone-mikoshi's published
image, `ghcr.io/jaimestill/capstone-mikoshi:0.2.0`, in its `FROM`, so the build compiles nothing.
Its `MIKOSHI_*` variables, set over the image's base configuration with `MIKOSHI_ENV` unset, point
Mikoshi at `nats`, `postgres`, and `seaweedfs` by service name with the published credentials
above, at Bunrei's API root `http://bunrei:8080/api`, and at the model gateway's `embedding` and
`agent` aliases. Mikoshi connects to database `mikoshi` as role `mikoshi`. The image embeds the web
client, which Mikoshi serves at `/`.

Mikoshi starts once Bunrei, `nats`, `postgres`, and `seaweedfs` are healthy, and reports healthy
while `/readyz` answers 200, probed with the image's bash as Bunrei's is. Compose passes
`MIKOSHI_GATEWAY_TOKEN` to it as `MIKOSHI_EMBEDDING_TOKEN` and `MIKOSHI_AGENT_TOKEN`, so search
and chat present Mikoshi's own interactive-class key, and an ingest's bulk load never slows them.
The root's `fnox.toml` holds that key, which `hosting key issue` issued to the consumer
`capstone-data-intelligence-mikoshi`, and only `stack:mikoshi` is granted it. To replace the
key, run `hosting key issue` with `--variable MIKOSHI_GATEWAY_TOKEN --rotate`. A
`MIKOSHI_EMBEDDING_TOKEN` or `MIKOSHI_AGENT_TOKEN` that the caller exports overrides that token.

Mikoshi's migrations, which run at startup, create the `vector` extension in database `mikoshi`.
From then on `stack:smoke` fails there with `extension "vector" already exists` until
`stack:reset` drops the volumes, so run `stack:smoke` before `stack:mikoshi`.

## Tasks

- `mise run stack:up` builds and starts the stack and waits until every service is healthy.
- `mise run stack:bunrei` does the same with Bunrei, granted `AI_GATEWAY_TOKEN`; the first build
  pulls Bunrei's image from GitHub's container registry.
- `mise run stack:mikoshi` does the same with Bunrei and Mikoshi, granted `AI_GATEWAY_TOKEN`; the
  first build pulls Mikoshi's image from GitHub's container registry.
- `mise run stack:down` stops it, Bunrei and Mikoshi included, and keeps the volumes.
- `mise run stack:reset` stops it, Bunrei and Mikoshi included, and drops the volumes, so the next
  `stack:up` starts empty.
- `mise run stack:smoke` proves each service of the running stack does its job, then deletes
  what it created; [`smoke.sh`](../scripts/smoke.sh) says how.
- `mise run ingest:live` proves ingest through Bunrei. Against the stack that `stack:mikoshi`
  starts, it creates a record through Mikoshi on 5000, passes only when the record's ingest ends
  `completed`, and deletes the record; [`ingest-live.sh`](../scripts/ingest-live.sh) says how.
- `mise run dataset:live` exercises the same Mikoshi ([`dataset.md`](dataset.md), "Commands").

`mise run currency` reports every root pin that trails its latest release, through two scripts.
[`scripts/currency.sh`](../scripts/currency.sh), the script shared with sqlate and Bunrei, covers
the mise tools, the Go module's go directive, toolchain line, and requirements, any workflow's
action pins, and each compose Dockerfile's `FROM` tag and source `ARG`, such as pgvector's
version. It compares Bunrei's and Mikoshi's `FROM` tags with each image's tags on GitHub's
container registry. [`scripts/currency-pep723.sh`](../scripts/currency-pep723.sh) covers the
package pins of the PEP 723 scripts that `PEP723_SCRIPTS` names. `currency` fails when either
script reports a trailing pin or fails. `mise run upgrade` runs both scripts to move those pins to
their latest release. For a pin listed in `HOLDS`, in
[`mise.toml`](../mise.toml), `currency` reports the hold's reason and `upgrade` leaves the pin as it
is.

## What the stack creates and exposes

The stack creates only each service's PostgreSQL role and empty database, and exposes only the
ports in the table above.

- The stack creates no JetStream stream, S3 bucket, database schema, or extension: each service
  creates its own. The S3 gateway's bucket auto-creation is off, so a write never creates a
  bucket.
- NATS keeps its default 1 MB `max_payload`, which [`events.md`](events.md), "Result batches", and
  [`protocol.md`](protocol.md), "Profiles and extraction", size against.
- NATS serves its monitoring endpoint on the container's loopback only (`127.0.0.1:8222`), for
  the health check; neither the host nor the other containers reach it.
- NATS opens no WebSocket listener; the browser reads Mikoshi's SSE relay
  ([`events.md`](events.md), "The browser's transport").
- The PostgreSQL server has pgvector built in, and the stack creates the `vector` extension in
  neither database: Mikoshi creates it in its own, and Bunrei uses none.

## The model gateway

The model gateway is not part of the stack. It runs as agentgateway, with one base
URL per alias, `https://agentgateway.lab.internal/<alias>/v1`, for `agent`, `vision`, `audio`, and
`embedding`, behind a Bearer key. Its HTTPS certificate comes from the lab's own CA, so the compose
files give Bunrei and Mikoshi the host's trusted certificates,
`/etc/ssl/certs/ca-certificates.crt`, which must include that CA. Bunrei holds a key of the bulk class and Mikoshi one of the
interactive class; ai-hosting's
[gateway document](https://github.com/standards-lab/ai-hosting/blob/6f7c1b327ef73f8dc8e78a5663b8c79fb24b76ea/docs/gateway.md#keys)
defines the classes and their limits. `.bunrei` `jobs` and `.mikoshi` `hybrid-search` each issue
their service's key with ai-hosting's `hosting key issue`, into that repository's own
`fnox.toml`. The Bunrei this stack runs presents the root's own bulk-class key instead
([Bunrei](#bunrei)), and its Mikoshi the root's interactive-class key ([Mikoshi](#mikoshi)).

## Running Mikoshi on the host

For Mikoshi's own development, Mikoshi runs from its checkout under `MIKOSHI_ENV=local`, which its
`mise.toml` sets, against the stack that `stack:bunrei` starts, with these overrides of its local
overlay:

| Variable | Value | What it reaches |
|---|---|---|
| `MIKOSHI_DATABASE_PORT` | `5439` | `postgres`; the overlay names its host |
| `MIKOSHI_DATABASE_NAME` | `mikoshi` | `postgres`'s database `mikoshi` |
| `MIKOSHI_DATABASE_USER` | `mikoshi` | the role that owns database `mikoshi` |
| `MIKOSHI_DATABASE_PASSWORD` | `mikoshi` | that role's password, or set it in a `secrets.json` |
| `MIKOSHI_NATS_URL` | `nats://127.0.0.1:4226` | `nats`, for Mikoshi's own streams |
| `MIKOSHI_INGEST_NATS_QUEUE_URL` | `nats://127.0.0.1:4226` | `nats`, for ingest's follow queue |
| `MIKOSHI_STORAGE_ENDPOINT` | `http://127.0.0.1:8335` | `seaweedfs`; the overlay names the access key `admin` |
| `MIKOSHI_STORAGE_KEY` | `secret` | `seaweedfs`'s secret key, or set it in a `secrets.json` |
| `MIKOSHI_BUNREI_BASE_URL` | `http://127.0.0.1:3000/api` | `bunrei`, which serves its API under `/api` |

The overlay already reads Bunrei's job stream on `nats://127.0.0.1:4226`. When
`MIKOSHI_BUNREI_BASE_URL` is unset, ingest is off and every item stays `pending`. When it names
Bunrei's root without `/api`, Bunrei answers each submission with 404 and the ingest never leaves
`pending`. The server embeds the web client, so `client:build` runs first; Mikoshi's
`mise run serve` runs both. The host-run Mikoshi serves on 127.0.0.1:8080, so `ingest:live` and
`dataset:live` reach it with `MIKOSHI_URL=http://127.0.0.1:8080`.
