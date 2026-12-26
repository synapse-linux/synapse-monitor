// SPDX-License-Identifier: MIT
workspace "Synapse Monitor" "First-party read-only system inspector for Synapse Linux (0.5.0-alpha.13)" {

    model {
        operator = person "Operator / User" "Inspects host processes, performance, services, startup entries, connections, and system information locally."

        kernelPseudoFs = softwareSystem "Linux Kernel Pseudo-FS" "Local read-only /proc and /sys kernel interfaces (stat, meminfo, diskstats, net/dev, net/tcp*, drm, hwmon, thermal, dmi)." "External"
        localSystemFiles = softwareSystem "Local System & Session Files" "Read-only systemd unit roots, cgroup slices, XDG autostart entries, and optional local pci.ids hardware database." "External"
        memoryCollector = softwareSystem "Root-Owned Memory Collector Cache" "Optional pre-existing /var/lib/node_exporter/textfile_collector/synapse_memory.prom (<=128 KiB, <=120s, immutable regular file) providing global i915 GEM and complete process-PSS metrics." "External"
        compositor = softwareSystem "Wayland / X11 Compositor & Fontconfig" "Local display server (AF_UNIX session socket) and system generic monospace font resolution." "External"

        synapseMonitor = softwareSystem "Synapse Monitor" "Read-only local system inspector with standalone C17 core and optional native Qt 6 / QML GUI." {
            cliCore = container "synapse-monitor (C17 Core)" "Autonomous CLI, interactive TUI, and bounded JSON/NDJSON producer. Zero sockets, zero subprocesses, zero mutation authority." "C17 (POSIX/Linux)" {
                cliParser = component "CLI & Options (main.c, cli.c)" "Closed enum parsing, subcommands (snapshot, watch, stream, describe, inspect), fail-closed bounds." "C17"
                probeLayer = component "Probe Layer (probe.c)" "Bounded /proc and /sys samplers, stack-buffered process reads, optional validated synapse_memory.prom consumer." "C17"
                inventoryLayer = component "Inventory Layer (inventory.c)" "Direct read-only systemd unit, XDG autostart, /proc/net socket-inode, DMI/OS, and PID/start-tick inspection parsers." "C17"
                reportLayer = component "Report & Correlation (report.c, views.c)" "PID+startTicks delta correlation, 60-sample ring history, filtering, grouping, and deterministic sorting." "C17"
                presentationLayer = component "Presentation & TUI (render.c, presentation.c, tui.c)" "Deterministic en_US text/TUI output, capability discovery (presentation/v1), and <2 MiB NDJSON streaming." "C17"
            }

            guiApp = container "synapse-monitor-gui (Qt 6 Native Shell)" "Optional standalone graphical frontend using Qt Quick software renderer, Basic style, THP opt-out, and 64 embedded .qm catalogs." "C++17 / Qt 6 / QML" {
                guiBootstrap = component "Bootstrap & Lifecycle (main.cpp, typography.cpp)" "PR_SET_THP_DISABLE, QSGRendererInterface::Software, Basic controls, generic monospace, view-change reclaim and 30-frame maintenance." "C++17 / Qt 6"
                localizationMgr = component "Localization Owner (localization.cpp, locales.inc)" "Launch-only pinned 64-locale selection, permanent en_US fallback, RTL layout direction for ar/fa/he." "C++17 / Qt 6"
                nativeAdapter = component "Native Adapter & Rows Model (monitor_adapter.cpp)" "Discovers sibling/installed core, owns fixed argv & child QProcess, validates <2 MiB frames/sequence/identities, owns <=512-row virtualized model, local sort, and opaque-token column filters." "C++17 / Qt 6"
                qmlViews = component "Presentation-Only QML Views (gui/qml/*.qml)" "Responsive Main shell, Processes, Performance, Services/Startup/Connections Inventory, Information, ProcessInspector, virtualized DataTable, and unified GpuSummaryCard." "QML / Qt Quick"
            }
        }

        // Context relationships
        operator -> synapseMonitor "Runs CLI/TUI commands or launches GUI" "Terminal / Local Desktop"
        synapseMonitor -> kernelPseudoFs "Reads bounded process, CPU, RAM, GPU, sensor, disk, network, and socket tables" "Read-only POSIX file I/O"
        synapseMonitor -> localSystemFiles "Reads bounded unit, autostart, cgroup, and optional pci.ids files" "Read-only POSIX file I/O"
        synapseMonitor -> memoryCollector "Optionally reads validated fresh GEM & complete PSS metrics" "Read-only bounded file I/O"
        synapseMonitor -> compositor "Renders software-rasterized window and resolves generic monospace font" "AF_UNIX / Fontconfig"

        // Container relationships
        operator -> cliCore "Invokes snapshot, watch, stream, describe, inspect" "CLI / TTY (en_US)"
        operator -> guiApp "Interacts with 6 views, local sorting/filtering, and Process Inspector" "Wayland / X11 Window"
        guiApp -> cliCore "Spawns fixed argv child (describe, stream --format ndjson, inspect --pid)" "Local Pipe (JSON / <2 MiB NDJSON)"
        cliCore -> kernelPseudoFs "Reads bounded /proc and /sys files" "POSIX openat/read"
        cliCore -> localSystemFiles "Reads bounded systemd/XDG/hwdata files" "POSIX open/read"
        cliCore -> memoryCollector "Validates and reads optional synapse_memory.prom" "POSIX fstat/read (<=128 KiB)"
        guiApp -> compositor "Presents software-rendered frames" "AF_UNIX Wayland/X11"

        // Component relationships
        cliParser -> probeLayer "Dispatches process/performance sampling"
        cliParser -> inventoryLayer "Dispatches service/startup/connection/info/inspect collection"
        probeLayer -> reportLayer "Provides bounded two-phase samples"
        inventoryLayer -> reportLayer "Provides sanitized inventory records"
        reportLayer -> presentationLayer "Passes prepared rows and summaries"

        guiBootstrap -> localizationMgr "Selects pinned locale once before QML load"
        guiBootstrap -> nativeAdapter "Creates adapter with discovered core path"
        guiBootstrap -> qmlViews "Loads qrc:/qml/Main.qml and runs deferred memory reclaim"
        qmlViews -> nativeAdapter "Calls typed Q_INVOKABLE slots (selectView, requestSort, setColumnFilter, inspectProcess)"
        nativeAdapter -> cliCore "Runs describe, bounded NDJSON stream, and single-flight inspect child" "QProcess stdio pipe"

        // Deployment model
        deploymentEnvironment "LocalLinuxHost" {
            deploymentNode "Synapse Linux x86-64 Host" "Single-host unprivileged user session; host network namespace with AF_UNIX-only sandbox for guarded previews." "Linux x86-64 (baseline ISA)" {
                deploymentNode "Core Package Payload (install-cli)" "/usr/bin/synapse-monitor, JSON schemas, docs, MIT license. Zero Qt dependencies." "Disjoint CLI Package" {
                    containerInstance cliCore
                }
                deploymentNode "GUI Package Payload (install-gui)" "/usr/bin/synapse-monitor-gui, org.synapse.Monitor.desktop, catalog coverage/locales metadata. Requires matching core version." "Disjoint GUI Package" {
                    containerInstance guiApp
                }
            }
        }
    }

    views {
        systemContext synapseMonitor "SystemContext" "C4 System Context — Synapse Monitor" {
            include *
            autoLayout
        }

        container synapseMonitor "Containers" "C4 Containers — C17 Core and Native Qt 6 GUI" {
            include *
            autoLayout
        }

        component cliCore "CoreComponents" "C4 Components — synapse-monitor C17 Core" {
            include *
            autoLayout
        }

        component guiApp "GuiComponents" "C4 Components — synapse-monitor-gui" {
            include *
            autoLayout
        }

        dynamic synapseMonitor "RuntimeStreamAndInspect" "Runtime capability discovery, bounded NDJSON stream, local sort/filter, and identity-revalidated process inspection" {
            guiBootstrap -> localizationMgr "1. Select launch/session locale (en_US fallback)"
            nativeAdapter -> cliCore "2. Run describe --format json (presentation/v1)"
            nativeAdapter -> cliCore "3. Spawn stream --view processes --format ndjson --interval-ms 2000"
            cliCore -> kernelPseudoFs "4. Read two-phase bounded /proc & /sys snapshots"
            cliCore -> nativeAdapter "5. Emit <2 MiB NDJSON frame (sequence 0, 1, ...)"
            nativeAdapter -> qmlViews "6. Reconcile <=512 rows incrementally into virtualized viewport"
            qmlViews -> nativeAdapter "7. Request sort or opaque-token filter (local, zero restart)"
            qmlViews -> nativeAdapter "8. Request inspectProcess(pid, startTicks)"
            nativeAdapter -> cliCore "9. Run single-flight inspect --pid PID --format json & verify startTicks"
            autoLayout
        }

        deployment synapseMonitor "LocalLinuxHost" "Deployment" "C4 Deployment — Disjoint Core/GUI Split on Local Linux Host" {
            include *
            autoLayout
        }

        styles {
            element "Person" {
                shape Person
                background #0f4c81
                color #ffffff
            }
            element "Software System" {
                background #1f6fb2
                color #ffffff
            }
            element "External" {
                background #64748b
                color #ffffff
            }
            element "Container" {
                background #2563eb
                color #ffffff
            }
            element "Component" {
                background #3b82f6
                color #ffffff
            }
        }
    }
}
