let builtInCommands: [Command] = [
    Command(
        id: "demo.list",
        title: "List Demo",
        iconSystemName: "list.bullet",
        kind: .builtin,
        execution: .javascript(source: listDemoScript)
    ),
    Command(
        id: "demo.grid",
        title: "Grid Demo",
        iconSystemName: "square.grid.2x2",
        kind: .builtin,
        execution: .javascript(source: gridDemoScript)
    ),
    Command(
        id: "demo.chat",
        title: "Chat Demo",
        iconSystemName: "message",
        kind: .builtin,
        execution: .javascript(source: chatDemoScript)
    )
]

private let listDemoScript = #"""
function run(requestJSON) {
  const request = JSON.parse(requestJSON);
  host.log("Running list demo for " + request.commandID);
  return JSON.stringify({
    payload: {
      type: "list",
      list: {
        title: "Sample List",
        items: [
          {
            id: "item-1",
            title: "Open Emoji Grid",
            iconSystemName: "square.grid.2x2",
            destination: {
              type: "grid",
              grid: {
                title: "Emoji Grid",
                items: [
                  { id: "g1", iconSystemName: "face.smiling", accessibilityLabel: "Smile", destination: null },
                  { id: "g2", iconSystemName: "heart", accessibilityLabel: "Heart", destination: null },
                  { id: "g3", iconSystemName: "star", accessibilityLabel: "Star", destination: null },
                  { id: "g4", iconSystemName: "bolt", accessibilityLabel: "Bolt", destination: null },
                  { id: "g5", iconSystemName: "moon", accessibilityLabel: "Moon", destination: null },
                  {
                    id: "g6",
                    iconSystemName: "message",
                    accessibilityLabel: "Open Chat",
                    destination: {
                      type: "chat",
                      chat: {
                        title: "Grid Chat",
                        messages: [
                          { id: "gm1", role: "assistant", content: "You opened chat from grid.", destination: null },
                          { id: "gm2", role: "user", content: "Back takes you to grid first.", destination: null }
                        ]
                      }
                    }
                  }
                ]
              }
            }
          },
          { id: "item-2", title: "Open Assistant Chat", iconSystemName: "message", destination: {
            type: "chat",
            chat: {
              title: "Assistant Chat",
              messages: [
                { id: "m1", role: "system", content: "You are a helpful launcher assistant.", destination: null },
                { id: "m2", role: "user", content: request.context.query || "Show me the latest updates.", destination: null },
                { id: "m3", role: "assistant", content: "This chat is pushed on top of list view.", destination: null }
              ]
            }
          } },
          { id: "item-3", title: "Static List Item", iconSystemName: "checklist", destination: null }
        ]
      }
    },
    actions: [],
    metadata: { source: "list-demo" }
  });
}
"""#

private let gridDemoScript = #"""
function run(requestJSON) {
  const request = JSON.parse(requestJSON);
  host.log("Running grid demo for " + request.commandID);
  return JSON.stringify({
    payload: {
      type: "grid",
      grid: {
        title: "Emoji Grid",
        items: [
          { id: "g1", iconSystemName: "face.smiling", accessibilityLabel: "Smile", destination: null },
          { id: "g2", iconSystemName: "heart", accessibilityLabel: "Heart", destination: null },
          { id: "g3", iconSystemName: "star", accessibilityLabel: "Star", destination: null },
          { id: "g4", iconSystemName: "bolt", accessibilityLabel: "Bolt", destination: null },
          { id: "g5", iconSystemName: "moon", accessibilityLabel: "Moon", destination: null },
          { id: "g6", iconSystemName: "flame", accessibilityLabel: "Flame", destination: null },
          { id: "g7", iconSystemName: "leaf", accessibilityLabel: "Leaf", destination: null },
          { id: "g8", iconSystemName: "cloud", accessibilityLabel: "Cloud", destination: null },
          { id: "g9", iconSystemName: "book", accessibilityLabel: "Book", destination: null },
          { id: "g10", iconSystemName: "gift", accessibilityLabel: "Gift", destination: null }
        ]
      }
    },
    actions: [],
    metadata: { source: "grid-demo" }
  });
}
"""#

private let chatDemoScript = #"""
function run(requestJSON) {
  const request = JSON.parse(requestJSON);
  host.log("Running chat demo for " + request.commandID);
  return JSON.stringify({
    payload: {
      type: "chat",
      chat: {
        title: "Assistant Chat",
        messages: [
          { id: "m1", role: "system", content: "You are a helpful launcher assistant.", destination: null },
          { id: "m2", role: "user", content: request.context.query || "Show me the latest updates.", destination: null },
          { id: "m3", role: "assistant", content: "You can open files, run commands, and search docs from here.", destination: null }
        ]
      }
    },
    actions: [],
    metadata: { source: "chat-demo" }
  });
}
"""#
