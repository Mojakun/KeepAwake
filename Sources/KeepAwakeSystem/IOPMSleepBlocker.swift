import Foundation
import IOKit.pwr_mgt
import KeepAwakeCore

public struct SleepBlockerError: LocalizedError {
    public let code: IOReturn
    public var errorDescription: String? { Strings.ioKitError(code: code) }
}

/// Cannot prevent sleep when the lid is closed or sleep is requested manually
public final class IOPMSleepBlocker: SleepBlocker {
    public static let assertionName = "KeepAwake: user requested"

    private var assertionID: IOPMAssertionID = 0
    public var isBlocking: Bool { assertionID != 0 }

    public init() {}

    deinit { stop() }

    public func start() throws {
        guard !isBlocking else { return }
        var id: IOPMAssertionID = 0
        let result = IOPMAssertionCreateWithName(
            kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            Self.assertionName as CFString,
            &id)
        guard result == kIOReturnSuccess else { throw SleepBlockerError(code: result) }
        assertionID = id
    }

    public func stop() {
        guard isBlocking else { return }
        IOPMAssertionRelease(assertionID)
        assertionID = 0
    }
}
