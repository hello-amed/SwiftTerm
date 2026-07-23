import Testing
@testable import SwiftTerm

#if os(macOS)
import AppKit

struct CoreGraphicsRowCacheTests {
    @Test @MainActor func unchangedRowsReuseCacheAndMutationsRebuild() throws {
        let view = TerminalView(frame: CGRect(x: 0, y: 0, width: 320, height: 160))
        view.terminal.feed(text: "a")
        let row = view.terminal.displayBuffer.yDisp
        let line = view.terminal.displayBuffer.lines[row]
        let first = view.cachedAttributedLine(row: row, line: line, cols: view.terminal.cols)
        let second = view.cachedAttributedLine(row: row, line: line, cols: view.terminal.cols)
        let firstString = try #require(first.segments.first?.attributedString)
        let secondString = try #require(second.segments.first?.attributedString)

        #expect(firstString === secondString)

        view.terminal.feed(text: "b")
        let changed = view.cachedAttributedLine(row: row, line: line, cols: view.terminal.cols)
        let changedString = try #require(changed.segments.first?.attributedString)

        #expect(firstString !== changedString)
    }

    @Test @MainActor func presentationChangesInvalidateCache() {
        let view = TerminalView(frame: CGRect(x: 0, y: 0, width: 320, height: 160))
        view.terminal.feed(text: "a")
        let row = view.terminal.displayBuffer.yDisp
        let line = view.terminal.displayBuffer.lines[row]
        _ = view.cachedAttributedLine(row: row, line: line, cols: view.terminal.cols)

        #expect(!view.coreGraphicsRowCache.isEmpty)

        view.nativeForegroundColor = .systemRed

        #expect(view.coreGraphicsRowCache.isEmpty)
    }
}
#endif
