import Foundation
import SwiftUI

struct ChibiSprite: View {
    let index: Int
    let progress: CGFloat
    let direction: CGFloat

    private var imageName: String {
        index == 1 ? "Chibi2" : "Chibi1"
    }

    private var alpha: Double {
        guard progress > 0.0015 else { return 1 }
        let p = Double(progress)
        let fade = 1.0 - pow(p, 1.8)
        let cut = min(1.0, max(0.0, (1.0 - p) / 0.10))
        return fade * cut
    }

    var body: some View {
        Image(imageName)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(height: Metrics.spriteHeight)
            .offset(x: SpriteTimeline.slideX * progress * direction)
            .blur(radius: SpriteTimeline.blurMax * progress)
            .opacity(alpha)
    }
}
