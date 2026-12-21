import SwiftUI

struct InjectButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: Metrics.buttonWidth, height: Metrics.buttonHeight)
            .background(
                RoundedRectangle(cornerRadius: Metrics.cornerRadius, style: .continuous)
                    .fill(configuration.isPressed ? Palette.accent : Palette.background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Metrics.cornerRadius, style: .continuous)
                    .strokeBorder(Palette.accent, lineWidth: Metrics.borderWidth)
            )
            .foregroundStyle(configuration.isPressed ? Palette.background : Palette.white)
            .contentShape(RoundedRectangle(cornerRadius: Metrics.cornerRadius, style: .continuous))
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
