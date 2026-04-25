import XCTest

#if canImport(cmux_DEV)
@testable import cmux_DEV
#elseif canImport(cmux)
@testable import cmux
#endif

final class AppDelegateWindowFrameRestorationTests: XCTestCase {
    private let graceWindow: TimeInterval = 60

    func testCaptureStaleWhenTimestampIsNil() {
        XCTAssertTrue(
            AppDelegate.isPreSleepCaptureStale(
                capturedAt: nil,
                graceWindow: graceWindow,
                now: Date()
            )
        )
    }

    func testCaptureFreshWithinGraceWindow() {
        let now = Date()
        let recent = now.addingTimeInterval(-10)
        XCTAssertFalse(
            AppDelegate.isPreSleepCaptureStale(
                capturedAt: recent,
                graceWindow: graceWindow,
                now: now
            )
        )
    }

    func testCaptureStaleAtExactWindowBoundary() {
        let now = Date()
        let boundary = now.addingTimeInterval(-graceWindow)
        XCTAssertTrue(
            AppDelegate.isPreSleepCaptureStale(
                capturedAt: boundary,
                graceWindow: graceWindow,
                now: now
            )
        )
    }

    func testCaptureStaleBeyondGraceWindow() {
        let now = Date()
        let expired = now.addingTimeInterval(-(graceWindow + 1))
        XCTAssertTrue(
            AppDelegate.isPreSleepCaptureStale(
                capturedAt: expired,
                graceWindow: graceWindow,
                now: now
            )
        )
    }

    func testDefaultGraceWindowMatchesDeclaredConstant() {
        let now = Date()
        let insideDefault = now.addingTimeInterval(-(AppDelegate.postSleepFrameRestoreWindow - 1))
        XCTAssertFalse(
            AppDelegate.isPreSleepCaptureStale(capturedAt: insideDefault, now: now)
        )

        let outsideDefault = now.addingTimeInterval(-(AppDelegate.postSleepFrameRestoreWindow + 1))
        XCTAssertTrue(
            AppDelegate.isPreSleepCaptureStale(capturedAt: outsideDefault, now: now)
        )
    }
}
