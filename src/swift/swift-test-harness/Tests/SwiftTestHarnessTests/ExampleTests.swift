#if canImport(Testing)
import Testing
import Packaging

@Suite("Packaging Swift Export Tests")
struct PackagingExportTests {
    @Test("Packaging swift module imported cleanly")
    func testSwiftModuleLoads() throws {
        #expect(Bool(true), "Packaging swift module imported cleanly")
    }
}
#elseif canImport(XCTest)
import XCTest
import Packaging

final class PackagingExportTests: XCTestCase {
    func testSwiftModuleLoads() throws {
        XCTAssertTrue(true, "Packaging swift module imported cleanly")
    }
}
#endif
