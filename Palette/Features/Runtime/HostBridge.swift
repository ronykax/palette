import Foundation
import JavaScriptCore
import OSLog

@objc protocol JavaScriptHostBridgeExports: JSExport {
    func log(_ message: String)
}

@MainActor
final class HostBridge: NSObject, JavaScriptHostBridgeExports {
    private let logger = Logger(subsystem: "Palette.Runtime", category: "HostBridge")
    private let capabilities: CommandCapabilities
    private let requestID: String

    init(capabilities: CommandCapabilities, requestID: String) {
        self.capabilities = capabilities
        self.requestID = requestID
    }

    func log(_ message: String) {
        guard capabilities.canLog else { return }
        logger.debug("[\(self.requestID, privacy: .public)] \(message, privacy: .public)")
    }
}
