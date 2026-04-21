import SwiftUI
import AppKit

struct ContentView: View {
    @State private var searchText = ""
    @State private var selectedCommandID: String?
    @State private var pageStack: [PalettePage] = [.root]
    @State private var isExecuting = false
    @State private var errorMessage: String?
    @StateObject private var runtimeHost = RuntimeHost()

    private var filteredCommands: [Command] {
        let trimmedQuery = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else { return builtInCommands }
        return builtInCommands.filter { command in
            command.title.localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    private var selectedCommand: Command? {
        let commands = filteredCommands
        if let selectedCommandID, let command = commands.first(where: { $0.id == selectedCommandID }) {
            return command
        }
        return commands.first
    }

    private var isRootPage: Bool {
        guard let currentPage = pageStack.last else { return true }
        if case .root = currentPage.kind {
            return true
        }
        return false
    }

    private var currentPageTitle: String {
        pageStack.last?.title ?? "Commands"
    }

    var body: some View {
        VStack(spacing: 0) {
            if isRootPage {
                SearchBarView(text: $searchText)
                    .onSubmit {
                        Task {
                            await runSelectedCommand()
                        }
                    }
            } else {
                HStack {
                    Button("Back", systemImage: "chevron.left") {
                        popPage()
                    }
                    .buttonStyle(.plain)

                    Text(currentPageTitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }

            Divider()
                .padding(.horizontal, 16)

            pageContent()

            if isExecuting {
                Divider()
                    .padding(.horizontal, 16)
                Text("Running command...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 6)
            }

            if let errorMessage {
                Divider()
                    .padding(.horizontal, 16)
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onAppear {
            if selectedCommandID == nil {
                selectedCommandID = filteredCommands.first?.id
            }
        }
        .onChange(of: searchText) { _, _ in
            selectedCommandID = filteredCommands.first?.id
            errorMessage = nil
            resetToRoot()
        }
        .onMoveCommand(perform: handleMoveCommand)
        .onExitCommand {
            if pageStack.count > 1 {
                popPage()
            } else {
                NSApp.keyWindow?.close()
            }
        }
    }

    private func runSelectedCommand() async {
        guard !isExecuting else { return }
        guard let command = selectedCommand else { return }

        isExecuting = true
        errorMessage = nil
        defer { isExecuting = false }

        do {
            let envelope = try await runtimeHost.execute(
                command: command,
                query: searchText,
                isDarkMode: NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            )
            pushPayload(envelope.payload)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func handleMoveCommand(_ direction: MoveCommandDirection) {
        guard isRootPage else { return }
        let commands = filteredCommands
        guard !commands.isEmpty else { return }
        let currentIndex = commands.firstIndex(where: { $0.id == selectedCommandID }) ?? 0

        switch direction {
        case .down:
            let nextIndex = min(currentIndex + 1, commands.count - 1)
            selectedCommandID = commands[nextIndex].id
        case .up:
            let previousIndex = max(currentIndex - 1, 0)
            selectedCommandID = commands[previousIndex].id
        default:
            break
        }
    }

    @ViewBuilder
    private func pageContent() -> some View {
        if let page = pageStack.last {
            switch page.kind {
            case .root:
                RootCommandView(
                    commands: filteredCommands,
                    selectedCommandID: selectedCommandID
                ) { command in
                    selectedCommandID = command.id
                    Task {
                        await runSelectedCommand()
                    }
                }
            case .list(let payload):
                CommandListView(payload: payload, onPush: pushPayload)
            case .grid(let payload):
                CommandGridView(payload: payload, onPush: pushPayload)
            case .chat(let payload):
                CommandChatView(payload: payload, onPush: pushPayload)
            }
        } else {
            EmptyView()
        }
    }

    private func pushPayload(_ payload: CommandViewPayload) {
        pageStack.append(PalettePage(payload: payload))
    }

    private func popPage() {
        guard pageStack.count > 1 else { return }
        pageStack.removeLast()
    }

    private func resetToRoot() {
        if pageStack.count > 1 {
            pageStack = [.root]
        }
    }
}

//#Preview {
//    ContentView()
//}
