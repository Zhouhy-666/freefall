import Testing
@testable import FreefallClient

struct FrameGateDriftTests {
    @Test func reportsGradualChangesAgainstTheLastChangedFrame() {
        var gate = FrameGate(threshold: 6)
        var grid = [UInt8](repeating: 80, count: FrameGate.cols * FrameGate.rows)
        let changedCell = 10 * FrameGate.cols + 9
        #expect(gate.feed(grid, width: 1280, height: 800) == [0, 0, 1280, 800])

        grid[changedCell] = 84
        #expect(gate.feed(grid, width: 1280, height: 800) == nil)
        #expect(gate.lastMask == nil)
        grid[changedCell] = 88
        #expect(gate.feed(grid, width: 1280, height: 800) == [45, 50, 5, 5])
        #expect(gate.lastMask?[changedCell] == true)
        #expect(gate.lastMask?.filter { $0 }.count == 1)
        #expect(gate.feed(grid, width: 1280, height: 800) == nil)
        #expect(gate.lastMask == nil)
    }

    @Test func maskKeepsUnrelatedChangesApart() {
        // Two small changes in opposite corners: the rect around them is the
        // whole frame, but the mask marks only the two corner cells.
        var gate = FrameGate(threshold: 6)
        var grid = [UInt8](repeating: 80, count: FrameGate.cols * FrameGate.rows)
        #expect(gate.feed(grid, width: 1280, height: 800) == [0, 0, 1280, 800])

        let topRight = 0 * FrameGate.cols + (FrameGate.cols - 1)
        let bottomLeft = (FrameGate.rows - 1) * FrameGate.cols
        grid[topRight] = 200
        grid[bottomLeft] = 200
        #expect(gate.feed(grid, width: 1280, height: 800) == [0, 0, 1280, 800])
        let mask = gate.lastMask
        #expect(mask?.filter { $0 }.count == 2)
        #expect(mask?[topRight] == true && mask?[bottomLeft] == true)
        // A button in the middle of the frame did not change.
        let middle = (FrameGate.rows / 2) * FrameGate.cols + FrameGate.cols / 2
        #expect(mask?[middle] == false)
    }
}
