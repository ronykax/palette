import XCTest
@testable import Palette

final class RuntimeProtocolTests: XCTestCase {
    func testCommandViewPayloadRoundTripForList() throws {
        let envelope = CommandResultEnvelope(
            payload: .list(
                ListPayload(
                    title: "Sample",
                    items: [
                        ListItemPayload(
                            id: "1",
                            title: "First",
                            iconSystemName: "sparkle",
                            destination: nil
                        )
                    ]
                )
            ),
            metadata: ["source": "test"]
        )

        let data = try JSONEncoder().encode(envelope)
        let decoded = try JSONDecoder().decode(CommandResultEnvelope.self, from: data)

        switch decoded.payload {
        case .list(let listPayload):
            XCTAssertEqual(listPayload.title, "Sample")
            XCTAssertEqual(listPayload.items.count, 1)
            XCTAssertEqual(decoded.metadata["source"], "test")
        default:
            XCTFail("Expected list payload")
        }
    }
}
