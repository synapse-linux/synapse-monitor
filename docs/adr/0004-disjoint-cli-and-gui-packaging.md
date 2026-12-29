<!-- SPDX-License-Identifier: MIT -->
# ADR-0004: Disjoint Core (`install-cli`) and Graphical (`install-gui`) Build and Packaging Targets

- **Status:** Accepted
- **Date:** 2026-04-04 (Alpha 13 baseline, `develop@2fbbe1a`)

## Context

Synapse Linux compositions include headless/minimal installations that must
never pull Qt 6, desktop entries, or graphical metadata, alongside desktop
installations that ship both the C17 core and the native Qt 6 frontend. A
combined-only build or install target blurs package ownership and risks probing
or depending on Qt during core-only builds.

## Decision

Provide explicit build gating and disjoint installation payloads in `Makefile`:

1. **Explicit `BUILD_GUI` mode (`0`, `1`, `auto`):** Reject any unrecognized
   value fail-closed. When `BUILD_GUI=0`, never invoke `qmake6`, `pkg-config`,
   `moc`, `rcc`, or `lrelease6`. When `BUILD_GUI=1`, fail closed if any required
   Qt 6 SDK component (`Qt6Core`, `Qt6Gui`, `Qt6Qml`, `Qt6Quick`,
   `Qt6QuickControls2`, `Qt6Test`, `moc`, `rcc`, `lrelease6`) is absent.
2. **Disjoint `install-cli` payload:** Installs only `/usr/bin/synapse-monitor`,
   JSON schemas, core documentation, and the core MIT license copy. Installs no
   GUI binary, Qt dependency, desktop entry, or service unit.
3. **Disjoint `install-gui` payload:** Installs only
   `/usr/bin/synapse-monitor-gui`, `org.synapse.Monitor.desktop`,
   `catalog-coverage.json`, `locales.json`, `localization.md`, and the GUI MIT
   license copy. Packages built from `install-gui` require the exact matching
   core package version/release. Neither target installs a collector daemon,
   autostart file, or user state.

## Consequences

- **Positive:** Headless/core packages remain free of Qt dependencies and clean
  file-ownership boundaries prevent package conflicts during split packaging.
- **Positive:** Verified automatically by `tests/test_distribution.py` (which
  traps `QMAKE6` and `PKG_CONFIG` to prove `BUILD_GUI=0` never probes Qt).
- **Trade-off:** Packaging recipes must maintain exact version/release lockstep
  between the GUI package and core package.
