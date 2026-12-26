<!-- SPDX-License-Identifier: MIT -->
# ADR-0003: Qt Quick Software Renderer, Controls Basic Style, THP Opt-Out, and Reclaim Cadence

- **Status:** Accepted
- **Date:** 2026-04-04 (Alpha 10–12 baseline, `develop@2fbbe1a`)

## Context

A system monitor must not itself dominate host memory or distort the graphics
memory footprint it observes. On integrated-GPU targets (such as Intel i915),
hardware-accelerated Qt Quick scene graphs allocate substantial driver GEM
buffers and shader caches, transparent huge pages (THP) inflate process RSS/PSS
granularity, and destroyed QML views retain cached component trees and glibc
heap arenas across view transitions.

## Decision

Configure the `synapse-monitor-gui` process deterministically before creating
`QGuiApplication` or any QML window:

1. **Process-scoped THP opt-out:** Call `prctl(PR_SET_THP_DISABLE, 1L, 0L, 0L, 0L)`
   at entry in `gui/main.cpp`; fail closed (exit 70) if the kernel rejects it.
2. **Qt Quick software graphics API:** Pin
   `QQuickWindow::setGraphicsApi(QSGRendererInterface::Software)` and verify the
   instantiated `QQuickWindow` uses the software renderer before continuing.
3. **Deterministic Controls Basic style:** Pin
   `QQuickStyle::setStyle(QStringLiteral("Basic"))` to keep custom Synapse
   presentation consistent while avoiding heavier native/platform style plugins.
4. **Bounded memory reclamation:** Schedule a 400 ms deferred reclaim pass
   after the first accepted frame of each real view transition
   (`sendPostedEvents(DeferredDelete)`, `engine.collectGarbage()`,
   `engine.trimComponentCache()`, `malloc_trim(0)`), cancelling stale passes on
   rapid switches; additionally run a lightweight 30-frame periodic maintenance
   pass (`DeferredDelete`, `collectGarbage()`, `malloc_trim(0)`). Default the
   GUI refresh interval to 2,000 ms (selectable from `500`, `1000`, `2000`,
   `5000` ms).

## Consequences

- **Positive:** Eliminates GPU driver/GEM allocation inflation caused by the
  monitor itself and supports the Alpha 12 sustained target budget (`<4%` of
  one logical CPU and `<64 MiB` PSS over 30 s on the real-host Processes view).
- **Positive:** Ensures deterministic offscreen and desktop rendering without
  GPU driver shader quirks.
- **Trade-off:** Software rasterization consumes CPU cycles proportional to
  window pixel area and redraw rate; high-DPI/high-refresh native Wayland
  behavior must still be qualified per target composition.
