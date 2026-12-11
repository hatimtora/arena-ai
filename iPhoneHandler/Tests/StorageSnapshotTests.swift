import XCTest
@testable import iPhoneHandler

final class StorageSnapshotTests: XCTestCase {
    func testUsedCapacityIsDerivedFromTotalAndAvailable() {
        let snapshot = StorageSnapshot(totalBytes: 1_000, availableBytes: 250)

        XCTAssertEqual(snapshot.usedBytes, 750)
        XCTAssertEqual(snapshot.usedFraction, 0.75, accuracy: 0.0001)
        XCTAssertEqual(snapshot.usedPercent, 75)
    }

    func testAvailableCapacityIsClampedToDeviceTotal() {
        let snapshot = StorageSnapshot(totalBytes: 100, availableBytes: 150)

        XCTAssertEqual(snapshot.availableBytes, 100)
        XCTAssertEqual(snapshot.usedBytes, 0)
        XCTAssertEqual(snapshot.usedPercent, 0)
    }

    func testNegativeCapacityDoesNotProduceNegativeValues() {
        let snapshot = StorageSnapshot(totalBytes: -1, availableBytes: -8)

        XCTAssertEqual(snapshot.totalBytes, 0)
        XCTAssertEqual(snapshot.availableBytes, 0)
        XCTAssertEqual(snapshot.usedBytes, 0)
        XCTAssertEqual(snapshot.usedFraction, 0)
    }
}
