import Foundation
import SwiftUI

/// "waiting for csgo" / "injecting" — every glyph rides its own sine wave.
struct WaveText: View {
    let text: String
    var size: CGFloat = Metrics.injectSize
    var amplitude: CGFloat = 3
    var frequency: Double = 6
    var phaseStep: Double = 0.4

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let characters = Array(text)

            HStack(spacing: 0) {
                ForEach(characters.indices, id: \.self) { index in
                    Text(String(characters[index]))
                        .font(.rubik(size))
                        .foregroundStyle(Palette.white)
                        .offset(y: amplitude * CGFloat(sin(t * frequency + Double(index) * phaseStep)))
                }
            }
        }
    }
}

/// "injected" — letters pulse between white and the pale purple-blue accent.
struct PulseText: View {
    let text: String
    let start: Date
    var size: CGFloat = Metrics.injectSize

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { context in
            let t = context.date.timeIntervalSince(start)
            let phase = 0.5 * (1.0 + sin(t * 4.0))
            let color = Palette.pulse(phase)
            let characters = Array(text)

            HStack(spacing: 0) {
                ForEach(characters.indices, id: \.self) { index in
                    Text(String(characters[index]))
                        .font(.rubik(size))
                        .foregroundStyle(color)
                }
            }
        }
    }
}
