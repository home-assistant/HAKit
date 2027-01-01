@testable import HAKit
import XCTest

internal class HAErrorTests: XCTestCase {
    func testLocalizedDescription() {
        let error1 = HAError.internal(debugDescription: "msg1")
        XCTAssertEqual(error1.localizedDescription, "msg1")

        let error2 = HAError.external(.init(code: "code", message: "msg2"))
        XCTAssertEqual(error2.localizedDescription, "msg2")

        let underlying = NSError(domain: "test", code: 123, userInfo: [:])
        let error3 = HAError.underlying(underlying)
        XCTAssertEqual(error3.localizedDescription, underlying.localizedDescription)
    }

    func testExternalErrorInitWithBad() {
        XCTAssertEqual(HAError.ExternalError(true), .invalid)
        XCTAssertEqual(HAError.ExternalError([:]), .invalid)
        XCTAssertEqual(HAError.ExternalError(["code": nil, "message": "message"]), .invalid)
    }

    func testExternalErrorInitWithGood() {
        let error1 = HAError.ExternalError(["code": "code1", "message": "msg"])
        XCTAssertEqual(error1.code, "code1")
        XCTAssertEqual(error1.message, "msg")

        let error2 = HAError.ExternalError(["code": "code2", "message": "msg2"])
        XCTAssertEqual(error2.code, "code2")
        XCTAssertEqual(error2.message, "msg2")
    }

    func testExternalErrorWithTranslation() {
        let error = HAError.ExternalError([
            "code": "home_assistant_error",
            "message": "Rate limited until 10:00",
            "translation_domain": "marketplace",
            "translation_key": "rate_limited",
            "translation_placeholders": ["time": "10:00", "count": 3],
        ] as [String: Any])
        XCTAssertEqual(error, .init(
            code: "home_assistant_error",
            message: "Rate limited until 10:00",
            translationDomain: "marketplace",
            translationKey: "rate_limited",
            translationPlaceholders: ["time": "10:00", "count": "3"]
        ))
    }

    func testExternalErrorWithNullTranslation() {
        let error = HAError.ExternalError([
            "code": "code1",
            "message": "msg",
            "translation_key": NSNull(),
            "translation_placeholders": NSNull(),
        ] as [String: Any])
        XCTAssertEqual(error, .init(code: "code1", message: "msg"))
    }
}
