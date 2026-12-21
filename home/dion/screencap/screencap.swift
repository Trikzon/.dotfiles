// screencap: caps the maximum output of each color channel on the built-in display,
// so the panel never receives full-intensity values.
// Usage: screencap [--tune] <red max> <green max> <blue max>   (each 0.0–1.0)
// --tune adjusts the caps live from the keyboard. Stopping restores normal colors.
import CoreGraphics
import Foundation

let tune = CommandLine.arguments.contains("--tune")
let args = CommandLine.arguments.dropFirst().compactMap { Float($0) }
var (r, g, b): (Float, Float, Float) = args.count == 3 ? (args[0], args[1], args[2])
    : args.count == 1 ? (args[0], args[0], args[0]) : (0.85, 0.85, 0.85)
var savedTerminal = termios()

func displays() -> [CGDirectDisplayID] {
    var ids = [CGDirectDisplayID](repeating: 0, count: 16)
    var n: UInt32 = 0
    CGGetOnlineDisplayList(16, &ids, &n)
    return Array(ids.prefix(Int(n))).filter { CGDisplayIsBuiltin($0) != 0 }
}

func apply() {
    for d in displays() {
        CGSetDisplayTransferByFormula(d, 0, r, 1, 0, g, 1, 0, b, 1)
    }
}

func values() -> String { String(format: "%.2f %.2f %.2f", r, g, b) }

func restore() -> Never {
    if tune { tcsetattr(STDIN_FILENO, TCSANOW, &savedTerminal) }
    CGDisplayRestoreColorSyncSettings()
    print(tune ? "\nFinal values: \(values())" : "\nRestored normal colors.")
    exit(0)
}

for sig in [SIGINT, SIGTERM] {
    signal(sig) { _ in restore() }
}

if tune {
    // Read single keypresses without waiting for Enter.
    tcgetattr(STDIN_FILENO, &savedTerminal)
    var raw = savedTerminal
    raw.c_lflag &= ~tcflag_t(ICANON | ECHO)
    tcsetattr(STDIN_FILENO, TCSANOW, &raw)

    print("r/R  g/G  b/B: lower/raise red, green, blue by 0.01.  q: quit")
    func show() {
        print("\r  R G B: \(values())   ", terminator: "")
        fflush(stdout)
    }
    apply()
    show()
    var key: UInt8 = 0
    while read(STDIN_FILENO, &key, 1) == 1 {
        switch UnicodeScalar(key) {
        case "r": r -= 0.01
        case "R": r += 0.01
        case "g": g -= 0.01
        case "G": g += 0.01
        case "b": b -= 0.01
        case "B": b += 0.01
        case "q", "\n": restore()
        default: continue
        }
        (r, g, b) = (min(max(r, 0.3), 1), min(max(g, 0.3), 1), min(max(b, 0.3), 1))
        apply()
        show()
    }
    restore()
}

print("Capping built-in display at R G B \(values()). Press Ctrl-C to stop.")
apply()
// macOS can reset the color tables (sleep, Night Shift, display changes), so re-apply regularly.
Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in apply() }
RunLoop.main.run()
