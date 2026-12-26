<!-- SPDX-License-Identifier: MIT -->
# ADR-0005: Pinned 64-Locale Embedded GUI Catalogs, Launch-Only Selection, and Deterministic `en_US` CLI

- **Status:** Accepted
- **Date:** 2026-04-04 (Alpha 8–13 baseline, `develop@2fbbe1a`)

## Context

Synapse Linux localization policy requires first-party CLI/TUI output to remain
deterministic `en_US`, machine contracts to remain locale-neutral, and
first-party GUIs to support the 64 pinned CachyOS release locales with `en_US`
fallback and typed translation IDs (`qsTrId`). At the same time, documentation
and build metadata must be strictly honest about which catalogs have authored
translations versus explicit English development fallbacks, and runtime language
switching must not inject untrusted paths or mutate backend invocations.

## Decision

1. **Deterministic CLI and locale-neutral JSON:** Call `setlocale(LC_ALL, "C")`
   at core entry (`src/main.c`). Informative CLI commands (`--version`,
   `--help`, `describe --format json`) remain byte-identical across `C` and all
   64 pinned locale environment requests.
2. **Pinned 64-locale embedded `.qm` resources:** Pin `gui/i18n/locales.json`
   by SHA-256 in `tools/catalogs.py` and compile all 64 `.ts` catalogs (157
   typed `synapse.monitor.*` IDs each) with
   `lrelease6 -fail-on-unfinished -fail-on-invalid`, embedding every `.qm` into
   `synapse-monitor-gui` via Qt RCC. Record explicit per-catalog authored vs
   fallback counts in `gui/i18n/coverage.json` (`en_US` and `it_IT` authored;
   62 explicit `en_US` fallbacks; `productionComplete: false`).
3. **Launch-only selection with permanent `en_US` fallback:** Select the locale
   once before QML loads via `--locale` or the first non-empty of
   `LC_ALL`, `LC_MESSAGES`, `LANG`, matching only the compiled allowlist
   (`gui/locales.inc`), Qt canonical names, and six base aliases
   (`en`/`it`/`cs`/`fi`/`tr`/`pt`). Always install the embedded `en_US`
   translator underneath the selected catalog; fail closed if `en_US` is
   missing. Set `Qt::RightToLeft` layout direction for `ar`, `fa`, and `he`.
   Expose no in-window language selector or filesystem catalog loader to QML.

## Consequences

- **Positive:** Eliminates runtime filesystem/URL catalog loading, prevents
  locale strings from reaching backend `argv`, and guarantees deterministic
  fallback when any message or catalog is missing.
- **Positive:** `tools/catalogs.py --check`, `tests/test_catalog_validation.py`,
  `tests/test_cli_locales.py`, and `test-localization` enforce placeholder
  integrity, exact ID parity, and honest fallback reporting.
- **Trade-off:** Users cannot switch GUI language without relaunching, and
  62 of the 64 locales still display English fallback text until reviewed
  translations are authored and qualified.
