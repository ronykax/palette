let builtInCommands: [Command] = (1...10).map { index in
    Command(name: "Command \(index)") {
        print("hello world")
    }
}
