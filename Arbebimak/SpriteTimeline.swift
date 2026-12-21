import CoreGraphics
import Foundation

struct SpriteFrame {
    let index: Int
    let progress: CGFloat
}

/// Port of the sprite timeline from the Win32 loader:
/// hold 1.06 s, slide up + blur + fade 0.27 s, swap at the invisible peak,
/// slide back 0.27 s. One full cycle is 1.6 s.
enum SpriteTimeline {
    static let cycle: Double = 1.6
    static let hold: Double = 1.06
    static let up: Double = 0.27
    static let down: Double = 0.27
    static let slideX: CGFloat = 30
    static let blurMax: CGFloat = 7

    static func smootherstep(_ x: Double) -> Double {
        let t = min(max(x, 0.0), 1.0)
        return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)
    }

    static func frame(elapsed: Double, spriteCount: Int = 2) -> SpriteFrame {
        guard elapsed > 0, spriteCount > 0 else {
            return SpriteFrame(index: 0, progress: 0)
        }

        let cycleIndex = Int(floor(elapsed / cycle))
        let phase = elapsed - Double(cycleIndex) * cycle

        var index: Int
        var progress: Double

        if phase < hold {
            index = cycleIndex & 1
            progress = 0
        } else if phase < hold + up {
            index = cycleIndex & 1
            progress = smootherstep((phase - hold) / up)
        } else {
            index = (cycleIndex + 1) & 1
            progress = smootherstep(1.0 - (phase - hold - up) / down)
        }

        if index < 0 || index >= spriteCount {
            index = 0
        }

        return SpriteFrame(index: index, progress: CGFloat(progress))
    }

    /// Sideways drift alternates with every swap, exactly like the original.
    static func direction(elapsed: Double) -> CGFloat {
        let cycleIndex = Int(floor(max(elapsed, 0.0) / cycle))
        return (cycleIndex & 1) == 1 ? 1 : -1
    }
}
