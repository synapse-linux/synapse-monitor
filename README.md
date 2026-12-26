<!-- SPDX-License-Identifier: MIT -->
# Synapse Monitor

Synapse Monitor is a first-party, read-only local system inspector for Synapse
Linux (`0.5.0-alpha.13`). Its standalone C17 core (`synapse-monitor`) provides
an interactive terminal interface and exact-major, locale-neutral JSON/NDJSON
contracts without requiring a graphical session. An optional native Qt 6 / QML
frontend (`synapse-monitor-gui`) consumes those bounded contracts over a local
pipe while keeping QML strictly presentation-only.

> **Development status (`0.5.0-alpha.13`):** Development source candidate on
> `develop`. All 64 pinned GUI locale catalogs are embedded, with `en_US` and
> `it_IT` authored and 62 explicit `en_US` development fallbacks
> (`productionComplete: false`). The CLI surface remains provisional, and this
> standalone GUI does not yet claim compliance with the future Synapse shared
> graphical plugin contract. Source integration does not imply package release,
> signing, native hardware acceptance, or deployment approval.

## Features

- **Six read-only views** — **Processes**, **Performance** (CPU, RAM, observed
  memory footprint, multi-GPU inventory, temperatures, fans, physical disks,
  network interfaces, 60-sample history), **Services**, **Startup Apps**,
  **Connections**, and **Information**.
- **Read-only Process Inspector** — PID/start-tick revalidated Linux UID/GID,
  capability masks, seccomp/no-new-privileges state, unique module basenames,
  and descriptor/socket counts without exposing paths, command lines, or
  environments.
- **Strict safety & privacy boundary** — Zero kill, signal, renice, dump,
  service, startup, cgroup, or connection-control authority; zero network
  sockets, listeners, subprocess shell commands, or outbound telemetry; host
  names, serial numbers, raw launch commands, and full paths are never exposed.
- **Explicit hardware availability** — Unavailable observations stay `null`
  rather than fabricated zeroes; integrated GPU temperatures are never inferred
  from CPU package sensors; optional root-owned `synapse_memory.prom` cache
  reads add fresh global i915 GEM and complete process-PSS accounting without
  elevating Monitor privileges.
- **Low-overhead native GUI** — Virtualized table viewport (up to 512 validated
  rows), synchronous native sorting and opaque-token per-column filters without
  restarting the stream, 2,000 ms default refresh cadence, Qt Quick `software`
  renderer, `Basic` controls style, process-scoped THP opt-out, and view-change
  memory reclamation.
- **Deterministic localization & split packaging** — Deterministic `en_US` CLI/TUI
  output; 64 pinned embedded GUI `.qm` catalogs selected once at launch (with
  RTL mirroring for `ar`, `fa`, `he` and no in-window switcher); disjoint
  `install-cli` and `install-gui` installation targets.

## Quick Start

### Prerequisites

- **Core CLI/TUI:** C17 compiler (GCC or Clang), POSIX/Linux headers, GNU Make.
- **Optional GUI:** C++17 compiler and Qt 6 SDK (`Qt6Core`, `Qt6Gui`, `Qt6Qml`,
  `Qt6Quick`, `Qt6QuickControls2`, `Qt6Test`, `moc`, `rcc`, `lrelease6`).

### Build and Test

```bash
# Build and test core (+ GUI automatically when Qt 6 SDK is present)
make clean all test

# Explicit core-only build (does not probe Qt)
make BUILD_GUI=0 clean cli

# Fail closed if Qt 6 SDK is absent
make BUILD_GUI=1 clean all
```

### Install Targets

```bash
# Disjoint core-only installation (no GUI, Qt dependency, or desktop entry)
make BUILD_GUI=0 DESTDIR=/path/to/stage install-cli

# Disjoint GUI payload (requires matching core version/release)
make BUILD_GUI=1 DESTDIR=/path/to/stage install-gui
```

### Run

```bash
synapse-monitor snapshot
synapse-monitor snapshot --view performance --format json
synapse-monitor stream --view processes --format ndjson --interval-ms 2000
synapse-monitor inspect --pid 1234 --format json
synapse-monitor watch
synapse-monitor-gui
```

## Documentation

- **[User Manual](docs/usermanual/index.adoc)** — CLI commands, interactive
  terminal keys, all six GUI views, Process Inspector, localization, and
  troubleshooting.
- **[Architecture (arc42)](docs/arc42/arc42-template.adoc)** — System context,
  building blocks, runtime and deployment views (C4), architectural decisions
  (ADRs), quality requirements, risks/technical debt, glossary, and appendices
  indexing detailed contracts, requirements, localization, schemas, and source
  status.

## Contributing & Policy

First-party work follows [AGENTS.md](AGENTS.md) and standard Git Flow. Release
history is recorded in [CHANGELOG.md](CHANGELOG.md).

## License

First-party source, tests, build definitions, and documentation are licensed
under the MIT License. See [LICENSE](LICENSE). Third-party libraries (such as
Qt 6) and system components retain their own licenses and notices.
