// Posts a left mouse click at a screen point (used to exercise live Quick Look panels).
// Usage: click X Y
import CoreGraphics
import Foundation

let a = CommandLine.arguments
guard a.count == 3, let x = Double(a[1]), let y = Double(a[2]) else {
    print("usage: click X Y"); exit(2)
}
let point = CGPoint(x: x, y: y)
let saved = CGEvent(source: nil)?.location
CGWarpMouseCursorPosition(point)
usleep(150_000)
for type in [CGEventType.mouseMoved, .leftMouseDown, .leftMouseUp] {
    let event = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: .left)
    event?.post(tap: .cghidEventTap)
    usleep(80_000)
}
usleep(150_000)
if let saved { CGWarpMouseCursorPosition(saved) }
