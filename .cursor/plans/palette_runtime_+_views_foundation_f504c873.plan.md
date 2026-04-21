---
name: Palette Runtime + Views Foundation
overview: Assess current project maturity and define a concrete implementation plan for per-command JavaScript runtimes plus foundational list/grid/chat views, optimized for MVP speed with a clean migration path to process isolation.
todos:
  - id: baseline-structure
    content: Audit and refactor current launcher command model to stable IDs, metadata, and real search filtering in ContentView-based flow
    status: completed
  - id: runtime-core
    content: Design and implement per-command JavaScriptCore runtime host with protocol-first request/result lifecycle and cancellation/timeout guards
    status: completed
  - id: view-contract
    content: Define shared command payload union for list/grid/chat outputs and action envelope
    status: completed
  - id: build-views
    content: Implement CommandListView, icon-only CommandGridView, and caption-text CommandChatView using existing list styling as baseline
    status: completed
  - id: input-accessibility
    content: Add keyboard navigation/execution flow and accessibility pass aligned with swiftui-pro guidance
    status: completed
  - id: tests-observability
    content: Add unit/UI tests plus structured runtime logging and run identifiers for diagnostics
    status: completed
  - id: isolation-migration
    content: Prepare clear migration seam from in-process runner to XPC/helper-process isolation without changing command protocol
    status: completed
isProject: false
---

# Palette Current State + Implementation Plan

## Where the project is today

- App shape is a minimal menu bar SwiftUI app with one main surface and placeholder settings in [`Palette/PaletteApp.swift`](Palette/PaletteApp.swift).
- The command model is currently only `name + action` in [`Palette/Command.swift`](Palette/Command.swift), with static demo data in [`Palette/BuiltInCommands.swift`](Palette/BuiltInCommands.swift).
- The launcher UI is a search bar + vertical command list in [`Palette/ContentView.swift`](Palette/ContentView.swift), with row rendering in [`Palette/CommandRowView.swift`](Palette/CommandRowView.swift) and search field styling in [`Palette/SearchBarView.swift`](Palette/SearchBarView.swift).
- Search text is captured but not used to filter commands yet.
- No extension runtime, no plugin discovery/loading pipeline, no SDK, no command protocol, no tests, no CI.
- Project is one app target (no helper target, no test bundle), from [`Palette.xcodeproj/project.pbxproj`](Palette.xcodeproj/project.pbxproj).

Essential current snippet showing unfinished wiring:

```swift
// Palette/ContentView.swift
@State private var searchText = ""

ForEach(Array(builtInCommands.enumerated()), id: \.offset) { _, command in
    Button(action: command.action) {
        CommandRowView(name: command.name)
    }
}
```

Why it matters:
- `searchText` currently has no data effect.
- index identity (`id: \.offset`) is brittle for future filtering/reordering.

## Decisions captured from you

- Runtime strategy: **MVP speed first** using in-process JavaScriptCore runtime per command invocation.
- Phase 1 scope: **runtime foundation + list/grid/chat view framework together**.

## Target architecture (Phase 1)

```mermaid
flowchart LR
  launcherUI[LauncherUI]
  commandRegistry[CommandRegistry]
  runtimeHost[RuntimeHost]
  jsRunner[JavaScriptCoreRunner]
  viewRenderer[ViewRenderer]

  launcherUI --> commandRegistry
  commandRegistry --> runtimeHost
  runtimeHost --> jsRunner
  jsRunner --> runtimeHost
  runtimeHost --> viewRenderer
  viewRenderer --> launcherUI
```

### Runtime model

- Each command invocation gets a fresh JS runtime instance (`JSVirtualMachine` + `JSContext`) to guarantee runtime separation at command level.
- Host APIs are exposed as capability-gated async bridges (protocol-first, JSON-serializable) so transport can later move to XPC without redesign.
- Command lifecycle is explicit: start, partial update, complete, error, cancel, timeout.

### View model

- Unify list/grid/chat output into a command result union with a shared envelope.
- Build three host-native SwiftUI surfaces:
  - **List view**: based on current command list structure/style.
  - **Grid view**: based on current list behavior but rendered as grid; each cell is **icon-only**.
  - **Chat view**: same interaction shell as list, row text reduced to caption scale.

## Concrete implementation phases

### Phase 0 - Stabilize baseline structure

- Introduce feature-based folder layout and split launcher concerns:
  - `Palette/Features/Launcher/...`
  - `Palette/Features/Runtime/...`
  - `Palette/Features/Views/...`
- Evolve `Command` into stable identity and metadata (`id`, `title`, `icon`, `kind`, execution descriptor).
- Replace index-based list identity with stable IDs and wire search filtering as derived state.

Files primarily touched:
- [`Palette/Command.swift`](Palette/Command.swift)
- [`Palette/BuiltInCommands.swift`](Palette/BuiltInCommands.swift)
- [`Palette/ContentView.swift`](Palette/ContentView.swift)

### Phase 1 - Runtime foundation (in-process, per invocation)

- Add runtime core:
  - `RuntimeHost` (invocation orchestration, timeout, cancellation, lifecycle state)
  - `JavaScriptCoreRunner` (fresh context per command)
  - `HostBridge` (capability-gated host API surface)
  - `CommandExecutionContext` (query text, selected item, session metadata)
- Define protocol objects now (transport-agnostic):
  - `CommandRequest`, `CommandProgress`, `CommandResult`, `CommandError`
- Add guards:
  - per-command timeout
  - payload size limits
  - structured error mapping

### Phase 2 - List/Grid/Chat host view framework

- Create shared rendering contract:
  - `CommandViewPayload` with cases `list`, `grid`, `chat`
  - shared actions and metadata envelope
- Implement host SwiftUI views:
  - `CommandListView`: mirrors current list shell and interaction style.
  - `CommandGridView`: icon-only cells, no visible text in cells.
  - `CommandChatView`: list-like shell, message rows with `.font(.caption)`.
- Add a view switch container that renders based on command output type.

Likely new paths:
- [`Palette/Features/Views/CommandListView.swift`](Palette/Features/Views/CommandListView.swift)
- [`Palette/Features/Views/CommandGridView.swift`](Palette/Features/Views/CommandGridView.swift)
- [`Palette/Features/Views/CommandChatView.swift`](Palette/Features/Views/CommandChatView.swift)
- [`Palette/Features/Views/CommandViewPayload.swift`](Palette/Features/Views/CommandViewPayload.swift)

### Phase 3 - Keyboard + accessibility parity (SwiftUI-pro aligned)

- Add palette-native keyboard behavior:
  - up/down selection
  - return to execute
  - escape to dismiss
- Ensure accessibility quality:
  - decorative icons hidden appropriately
  - clear labels for actionable rows
  - focus and hover states visually consistent
- Keep view files small/composable and avoid logic-heavy `body` blocks.

### Phase 4 - Testing + observability from day one

- Unit tests for:
  - protocol decoding/encoding
  - runtime lifecycle (timeout/cancel/error/success)
  - view payload mapping
- UI tests for list/grid/chat rendering and command invocation flow.
- Add structured logging and per-run IDs for diagnostics and future extension debugging.

## Migration path to stronger isolation (post-MVP)

- Keep protocol unchanged.
- Swap runtime transport from in-process runner to helper process/XPC runner.
- Add trust tiers:
  - trusted/local commands can remain in-process
  - untrusted/community commands run out-of-process
- Optional: helper pool once command load increases.

## Risks to manage early

- Runtime safety: unbounded scripts can hang UI if timeout/cancel are weak.
- Model churn: shipping list/grid/chat before stable payload schema risks rewrites.
- Discoverability debt: if command registry and runtime contracts are mixed into view files, maintenance cost will spike quickly.

## Definition of done for this plan

- Launcher can execute commands through per-invocation JS runtime host (in-process).
- Commands can return one of three typed payloads rendered in native list/grid/chat views.
- Grid cells are icon-only; chat rows mirror list style with smaller message text.
- Command identity, search behavior, keyboard interaction, and accessibility baseline are production-ready for MVP iteration.