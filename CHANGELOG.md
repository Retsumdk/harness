# Changelog

All notable changes to HARNESS are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project aims at
[semantic versioning](https://semver.org/spec/v2.0.0.html) from `v0.2.0` onward. Until
`v1.0.0` a minor bump may change the HTTP API; every such change is listed here.

## [0.2.0] — 2026-12-30

The container release. Nothing in the HTTP API changed since `0.1.0`; what changed is how you
can run it — a host without Bun, or without a build step, can now pull an image.

### Added

- **Container image.** A two-stage `Dockerfile` on `oven/bun:1.4-slim`: the build stage
  installs from `bun.lock` with `--frozen-lockfile` and runs `build:web`, and the runtime stage
  ships only `package.json`, `node_modules`, `src` and `dist`. It runs as a dedicated non-root
  `harness` user (uid 1001, not whatever the base image happens to use), keeps state on a
  declared `/data` volume through `HARNESS_HOME`, and declares a `HEALTHCHECK` that asks
  `/health` with `bun -e fetch` — the slim image has no `curl`.
- **GHCR publish workflow.** `.github/workflows/docker.yml` builds `linux/amd64` and
  `linux/arm64` and pushes to `ghcr.io/retsumdk/harness` on every push to `main` and every
  `v*` tag, tagged `main` / `latest` / semver, with an `org.opencontainers.image.source` label
  so the package links back to this repo. It then runs the image it just pushed and requires
  `/health` and `/` to answer, so an image that cannot boot fails the workflow instead of
  reaching a stranger.
- **README: a `docker run` quick start** beside the Bun path, plus the local `docker build`
  variant and the notes on the `/data` volume and the non-root health check.
- The `docker` repository topic.

### Changed

- The version is reported as `0.2.0` everywhere it is printed: `package.json`, `/health`,
  `/api/settings`, the CLI `version` command and the demo build.

### Notes

- `ghcr.io/retsumdk/harness` is public: `docker run` needs no GitHub login, and the multi-arch
  manifest covers Apple silicon as well as amd64.

## [0.1.0] — 2026-12-09

The first tagged release. HARNESS has been usable since November; this tag marks the point
where the feature set, the test suite and the documentation describe the same program, and
freezes the shape of the HTTP API until the next minor version.

### Added

- **Chat** — streaming replies over SSE, persisted conversation history, a provider and
  model picker, and a working tool loop: the model calls a workspace tool, sees the result
  and answers from it.
- **Files** — browse, read, edit, create, search and delete inside one workspace directory.
  Paths are confined to the workspace root server-side; `..` and absolute paths are refused
  rather than normalised.
- **Agents** — persisted definitions (name, system prompt, provider/model, tool allowlist,
  step and token budgets) that run unattended as plan → tool call → observe → finish, with
  every step visible while it happens, cancellable, and replayable afterwards. Agents can
  spawn child agents, capped at depth 3.
- **Runs** — every run stored with its steps, tool arguments, tool results, token usage and
  final status (`running`, `succeeded`, `failed`, `cancelled`, `budget_exceeded`). A run a
  crash left behind is closed at the next boot instead of spinning forever.
- **Plugins** — integrations as declarative manifests with permissions, a typed config
  schema and namespaced tools, enabled, configured, disabled and uninstalled at runtime. A
  disabled plugin's tools are withdrawn from the registry immediately. Built-ins: GitHub
  (repository metadata, open issues) and Webhook (signed JSON POST to a public endpoint).
- **Modules** — the application is a set of modules (`core`, `fs`, `tools`, `providers`,
  `chat`, `agents`, `plugins`). Stopping one makes its routes answer `409` instead of
  pretending to work, and a stop that would strand a dependant is refused.
- **CLI** — `bun run cli chat`, `run-agent`, `ls`, `files cat|write|rm|search`, `agents`,
  `plugins`, `health`: a thin client of the same HTTP API, so anything clickable is also
  scriptable. `HARNESS_TOKEN` and `HARNESS_URL` come from the environment, `--token`,
  `--base` and `--json` override per call, and the exit codes separate "done" from "the
  server refused" from "your command was wrong".
- **Providers** — any OpenAI-compatible endpoint via `OPENAI_BASE_URL` / `OPENAI_API_KEY` /
  `OPENAI_MODEL`, plus the bundled `mock` provider, which still calls real workspace tools.
  That is what makes the browser demo show a genuine tool loop with no key.
- **Demo** — a static build of the real client over in-memory storage, seeded with two
  agents, three files and two finished runs, published at
  <https://retsumdk.github.io/harness-demo/>. Linked from the README with a screenshot of
  the workspace.
- **MIT license**, the design and delivery notes (`DESIGN.md`, `DEMO.md`,
  `DELIVERY.md`, `KNOWN-DEFECTS.md`, `docs/EXTENDING.md`) and a suite of **269 tests across
  25 files** (`bun test`, 0 failures, ~2 s), with `bunx tsc --noEmit`, `vite build`,
  `smoke`, `e2e` and `perf` as the further gates.

### Fixed before the tag

- Opening a file no longer empties the folder panel, and the folder breadcrumb navigates.
  The open file is carried in the Files URL, so a reload or a shared link lands on the same
  file.
- The seeded workspace README no longer claims files are on disk when the in-tab demo is
  serving them from memory.

### Known limitations

See [KNOWN-DEFECTS.md](./KNOWN-DEFECTS.md) for the current list, each with what it means in
practice. The ones worth knowing before deploying:

- One bearer token for the whole instance; there are no user accounts, and the web client
  keeps that token in `localStorage`.
- The shell tool is a command allowlist, not a syscall sandbox.
- Lists are unpaginated, and the SQLite store has no migration path yet — a schema change
  means a new database file.
- The static demo uses the mock provider only, and the hosted demo keeps conversations but
  forgets uploaded files on reload.

[0.2.0]: https://github.com/Retsumdk/harness/releases/tag/v0.2.0
[0.1.0]: https://github.com/Retsumdk/harness/releases/tag/v0.1.0
