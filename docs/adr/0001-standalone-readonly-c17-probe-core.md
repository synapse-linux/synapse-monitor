<!-- SPDX-License-Identifier: MIT -->
# ADR-0001: Standalone Read-Only C17 Core Without Shared Runtime Library or Mutation Authority

- **Status:** Accepted
- **Date:** 2026-04-04 (Alpha 1–13 baseline, `develop@2fbbe1a`)

## Context

Synapse Monitor must operate reliably in minimal, headless, rescue, and desktop
environments on Synapse Linux without pulling in a graphical stack, background
daemon, or external shared runtime library. System inspection also carries
high privacy and safety risk: exposing process command lines, environment
variables, host names, or serial numbers leaks secrets, while adding process or
service control authority turns a diagnostic viewer into a privileged mutation
surface.

## Decision

Implement `synapse-monitor` as a standalone, zero-external-library C17 POSIX
executable (no `libsynapse-core`, no Qt, no D-Bus client, no subprocess
execution, and no socket API calls):

1. **Direct read-only kernel and host parsing:** Read bounded local files under
   `/proc`, `/sys`, systemd unit roots, cgroup slices, XDG autostart
   directories, optional local `pci.ids`, and the optional pre-existing
   root-owned `synapse_memory.prom` cache.
2. **Zero mutation authority:** Provide no kill, signal, renice, dump,
   service-control, startup-edit, cgroup, mount, connection-termination, or
   privilege-escalation commands.
3. **Strict privacy redaction:** Never read process command lines during routine
   sampling and never expose command lines, environments, full executable or
   unit paths, mapping addresses, descriptor targets, host names, machine IDs,
   or serial numbers. Reduce executable and module references to bounded safe
   basenames and semantic scopes.
4. **Fail-closed bounds and inputs:** Enforce compile-time limits on directory
   scans, file sizes (4 KiB–2 MiB; 4 MiB streaming for `pci.ids`; 128 KiB for
   collector cache), output rows (`<=512`), filter length (`<=64` printable
   ASCII bytes), and closed enum sets for views, sorts, groups, layouts,
   themes, and columns.

## Consequences

- **Positive:** The core binary remains small, self-contained, auditable,
  reproducible, and usable in any console or SSH session without Qt or a
  running compositor.
- **Positive:** Security review is simplified because neither IPC listeners nor
  destructive code paths exist in the core binary.
- **Trade-off:** Read-only parsing of systemd units and cgroups cannot display
  transient D-Bus-only runtime properties, and privileged kernel counters (such
  as global i915 GEM allocation or full-system PSS) remain unavailable unless
  supplied by an already-existing validated root-owned collector file.
