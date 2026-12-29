<!-- SPDX-License-Identifier: MIT -->
# ADR-0002: Bounded `<2 MiB` Full-Frame NDJSON Stream and C++17 Virtualized Native Adapter

- **Status:** Accepted
- **Date:** 2026-04-04 (Alpha 4–12 baseline, `develop@2fbbe1a`)

## Context

Synapse workspace policy mandates a strict separation between the authoritative
C core, a bounded locale-neutral JSON contract, an owned typed native Qt bridge,
and presentation-only QML. Early prototypes that materialized all rows as QML
`Repeater` items or restarted the backend child on every column sort caused
high memory consumption, visible frame flashes, and unnecessary process
spawning.

## Decision

1. **Exact-major capability handshake and full-frame NDJSON:** The core exposes
   `describe --format json` (`synapse.monitor.presentation/v1`) and
   `stream --format ndjson`, emitting one complete view JSON object per line
   with `synapse.monitor.stream-frame/v1` zero-based contiguous sequence
   metadata, capped at 2 MiB per line (`MON_STREAM_LINE_MAX`) with blocking
   backpressure and stderr error termination.
2. **Native C++17 adapter authority (`MonitorAdapter`):** The native adapter
   discovers only the sibling binary or `/usr/bin/synapse-monitor` (test path
   overrides require `SYNAPSE_MONITOR_ALLOW_TEST_BACKEND=1`), owns fixed argv
   and child `QProcess` lifetimes, caps describe/inspection payloads at 256 KiB
   and stderr at 32 KiB, validates every schema major, field type, arithmetic
   invariant, contiguous sequence, and stable row identity (`pid + startTicks`,
   service `name`, startup `id`, non-zero `socketInode`), and fails closed with
   a bounded generic error ID on violation.
3. **Virtualized row model (`MonitorRowsModel`) and local presentation
   controls:** Cap the active cohort at 512 validated rows, reconcile updates
   incrementally by stable identity (batching recurring reorders into one
   layout/data update rather than whole-model resets), and render only viewport
   delegates plus a two-row cache via `ListView { reuseItems: true }`. Apply
   header sorting, loaded-row search, and per-column value filtering (using
   native-issued 64-hex SHA-256-sized opaque tokens) synchronously in memory
   without restarting the child stream or invalidating active process
   inspection.

## Consequences

- **Positive:** QML never parses JSON, discovers binaries, constructs argv, or
  materializes 512 simultaneous QML object trees.
- **Positive:** Sorting and column filtering respond immediately while keeping
  the live stream uninterrupted and preserving selected process inspection.
- **Trade-off:** Full-frame NDJSON transmits complete snapshots per tick rather
  than minimal deltas, relying on the 512-row ceiling and 2,000 ms default
  cadence to keep pipe bandwidth and CPU overhead low.
