import Foundation
import IOKit.pwr_mgt
import Testing
@testable import KeepAwakeSystem

private func ownAssertionCount() -> Int {
    var dict: Unmanaged<CFDictionary>?
    guard IOPMCopyAssertionsByProcess(&dict) == kIOReturnSuccess,
          let byPID = dict?.takeRetainedValue() as? [NSNumber: [[String: Any]]] else { return 0 }
    let mine = byPID[NSNumber(value: getpid())] ?? []
    return mine.filter { ($0[kIOPMAssertionNameKey] as? String) == IOPMSleepBlocker.assertionName }.count
}

// Not parallel: these count assertions across the whole process
@Suite(.serialized) struct IOPMSleepBlockerTests {
    @Test func initiallyNotBlocking() {
        let blocker = IOPMSleepBlocker()
        #expect(!blocker.isBlocking)
        #expect(ownAssertionCount() == 0)
    }

    @Test func startCreatesAssertion() throws {
        let blocker = IOPMSleepBlocker()
        defer { blocker.stop() }
        try blocker.start()
        #expect(blocker.isBlocking)
        #expect(ownAssertionCount() == 1)
    }

    @Test func stopReleasesAssertion() throws {
        let blocker = IOPMSleepBlocker()
        try blocker.start()
        blocker.stop()
        #expect(!blocker.isBlocking)
        #expect(ownAssertionCount() == 0)
    }

    @Test func startIsIdempotent() throws {
        let blocker = IOPMSleepBlocker()
        defer { blocker.stop() }
        try blocker.start()
        try blocker.start()
        #expect(ownAssertionCount() == 1)
    }

    @Test func stopWithoutStartDoesNothing() {
        let blocker = IOPMSleepBlocker()
        blocker.stop()
        #expect(!blocker.isBlocking)
    }

    @Test func deinitReleasesAssertion() throws {
        do {
            let blocker = IOPMSleepBlocker()
            try blocker.start()
            #expect(ownAssertionCount() == 1)
        }
        #expect(ownAssertionCount() == 0)
    }
}
