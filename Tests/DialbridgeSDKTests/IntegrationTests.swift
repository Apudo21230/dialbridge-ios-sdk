import XCTest
@testable import DialbridgeSDK

/// Opt-in live integration test against a running backend.
/// Skipped unless DIALBRIDGE_TEST_BASEURL and DIALBRIDGE_TEST_TOKEN are set.
final class IntegrationTests: XCTestCase {
    func testLiveCreateAndGetCall() async throws {
        let env = ProcessInfo.processInfo.environment
        guard let base = env["DIALBRIDGE_TEST_BASEURL"], let token = env["DIALBRIDGE_TEST_TOKEN"] else {
            throw XCTSkip("set DIALBRIDGE_TEST_BASEURL + DIALBRIDGE_TEST_TOKEN to run the live test")
        }
        let client = DialbridgeClient(baseURL: base, clientToken: token)

        let session = try await client.createCall(
            creatorNumber: "+919800000001",
            fanNumber: "+919800000002",
            bookingId: "live-test",
        )
        XCTAssertFalse(session.sessionId.isEmpty)
        XCTAssertEqual(session.status, "ringing")

        let fetched = try await client.getCall(sessionId: session.sessionId)
        XCTAssertEqual(fetched.sessionId, session.sessionId)
    }
}
