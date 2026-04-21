# Palette Architecture

This file explains how the app works, in simple terms, and how every Swift file is connected.

## Big Picture

Palette is a macOS menu bar app.

When you open it, you see a **Root view** (command list).  
Selecting a command runs JavaScript in its own JavaScriptCore runtime.  
That JS returns a typed payload (`list`, `grid`, or `chat`).  
The UI then **pushes** that payload as a new page on a page stack.  
Back pops the stack (like browser history).

## Runtime + UI Flow

1. `PaletteApp` creates the menu bar window and shows `ContentView`.
2. `ContentView` shows `RootCommandView` (the root page).
3. User selects a command from `builtInCommands`.
4. `RuntimeHost` creates a request and runs the command through a transport.
5. In-process transport uses `JavaScriptCoreRunner` to execute JS.
6. JS returns JSON that decodes into `CommandResultEnvelope` and `CommandViewPayload`.
7. `ContentView` pushes a new `PalettePage` (`list`, `grid`, or `chat`).
8. Views can push deeper pages through payload `destination`.
9. Back/Escape pops one page; at root, Escape closes the window.

## Core Concepts

- **Command**: app-level command definition (`id`, title, icon, execution descriptor).
- **Payload**: UI data returned by JS (`list`, `grid`, `chat`).
- **Page stack**: navigation history (`[PalettePage]`) inside `ContentView`.
- **Transport**: runtime execution backend (in-process now, XPC placeholder exists).

## File-by-File (Every Swift File)

### App Entry

- `Palette/PaletteApp.swift`
  - App entry point (`@main`).
  - Creates `MenuBarExtra` window and shows `ContentView`.
  - Defines placeholder Settings scene.

### Launcher UI Shell

- `Palette/ContentView.swift`
  - Main coordinator view.
  - Owns state: search text, selected command, page stack, execution/error state.
  - Filters root commands.
  - Runs selected command via `RuntimeHost`.
  - Pushes returned payloads as pages.
  - Handles keyboard move commands and Escape/back behavior.

- `Palette/SearchBarView.swift`
  - Search input UI used on the root page.
  - Binds to `searchText`.

- `Palette/CommandRowView.swift`
  - Shared row style (icon + title + hover/selection highlight).
  - Used by root rows and list rows for consistent visual style.

### Command Model + Built-in Command Source

- `Palette/Command.swift`
  - Defines `Command`.
  - Defines `CommandKind` and `CommandExecutionDescriptor` (currently JS execution).

- `Palette/BuiltInCommands.swift`
  - Declares built-in commands shown on root.
  - Stores JavaScript source strings for demo list/grid/chat commands.
  - Demonstrates nested destinations for push navigation.

### View Payload Model

- `Palette/Features/Views/CommandViewPayload.swift`
  - Core payload contracts decoded from JS output.
  - Defines:
    - `CommandResultEnvelope`
    - `CommandAction`
    - `CommandViewPayload` (`list`, `grid`, `chat`)
    - `ListPayload`, `GridPayload`, `ChatPayload`
    - item/message models with optional `destination` for push navigation.
  - Uses `indirect enum` so payload can reference nested payload destinations.

### Page Model + View Rendering

- `Palette/Features/Views/PalettePage.swift`
  - Defines first-class page model for stack navigation.
  - Page kinds: `root`, `list`, `grid`, `chat`.
  - Converts payloads to pages.

- `Palette/Features/Views/RootCommandView.swift`
  - Root page command list renderer.
  - Uses `CommandRowView` and calls back when command is selected.

- `Palette/Features/Views/CommandListView.swift`
  - List page renderer.
  - Uses `CommandRowView` for row appearance (same style as root).
  - No subtitle rendering.
  - Pushes destination payload when item has one.

- `Palette/Features/Views/CommandGridView.swift`
  - Grid page renderer.
  - Icon-only cells (no visible text in cells).
  - Pushes destination payload when a cell has one.

- `Palette/Features/Views/CommandChatView.swift`
  - Chat page renderer.
  - Message rows with caption text.
  - Pushes destination payload when a message has one.

- `Palette/Features/Views/CommandPayloadRenderer.swift`
  - Generic renderer for envelope payload switching.
  - Routes payload to list/grid/chat views.
  - Not the main active path in `ContentView` today (which switches by `PalettePage.Kind` directly), but it still matches the same payload contract.

### Runtime Protocol + Execution Layer

- `Palette/Features/Runtime/RuntimeProtocol.swift`
  - Runtime request/response protocol types.
  - Defines request context/capabilities, result/progress/error types.
  - Defines lifecycle events and runtime error enum.

- `Palette/Features/Runtime/CommandRuntimeTransport.swift`
  - Transport protocol abstraction for runtime execution.
  - Includes factory for in-process transport and XPC placeholder.
  - XPC path is scaffolded but not implemented yet.

- `Palette/Features/Runtime/HostBridge.swift`
  - JS bridge object exposed to JavaScript as `host`.
  - Currently supports capability-gated logging (`host.log()`).

- `Palette/Features/Runtime/JavaScriptCoreRunner.swift`
  - Creates a fresh `JSVirtualMachine` + `JSContext` per invocation.
  - Injects `HostBridge`.
  - Evaluates script, calls entry function, decodes returned JSON payload envelope.

- `Palette/Features/Runtime/InProcessJavaScriptRuntimeTransport.swift`
  - Concrete in-process transport using `JavaScriptCoreRunner`.
  - Returns `CommandResult`.

- `Palette/Features/Runtime/RuntimeHost.swift`
  - High-level runtime orchestrator used by `ContentView`.
  - Builds `CommandRequest`.
  - Handles timeout, cancellation, payload size limits, lifecycle publishing.
  - Logs run IDs and outcomes.
  - Supports runtime isolation mode selection (`inProcess` active, `xpc` placeholder).

### Tests

- `PaletteTests/RuntimeProtocolTests.swift`
  - Verifies payload envelope encode/decode round-trip for list payload.

- `PaletteTests/RuntimeHostTests.swift`
  - Verifies `RuntimeHost` success path with a stub transport.
  - Confirms returned payload is mapped correctly.

- `PaletteUITests/LauncherFlowUITests.swift`
  - Basic UI flow test: search + submit opens a page where back button appears.

## How Everything Is Tied Together

- `PaletteApp` -> `ContentView`
- `ContentView` -> `RootCommandView` (root page), and `CommandListView` / `CommandGridView` / `CommandChatView` (pushed pages)
- `ContentView` -> `RuntimeHost.execute(command:...)`
- `RuntimeHost` -> `CommandRuntimeTransport` (in-process now)
- `InProcessJavaScriptRuntimeTransport` -> `JavaScriptCoreRunner`
- `JavaScriptCoreRunner` -> `HostBridge` + JS source
- JS output -> `CommandResultEnvelope` / `CommandViewPayload`
- `CommandViewPayload` -> `PalettePage` pushed onto stack in `ContentView`

That is the full current architecture for all Swift files in this project.
