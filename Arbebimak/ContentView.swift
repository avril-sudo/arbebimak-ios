import SwiftUI
import UIKit

private enum LoaderState {
    case waiting
    case ready
    case injecting
    case injected
}

struct ContentView: View {
    @State private var state: LoaderState = .waiting
    @State private var animationStart: Date? = nil
    @State private var injectedStart: Date? = nil
    @State private var frozenSprite = 0

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Palette.background.ignoresSafeArea()

                content(width: proxy.size.width)
                    .frame(height: Metrics.contentHeight)
                    .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
        .onAppear {
            // Demo stand-in for "waiting for csgo.exe".
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                if self.state == .waiting {
                    self.state = .ready
                }
            }
        }
    }

    private func content(width: CGFloat) -> some View {
        ZStack {
            Text("arbebimak")
                .font(.rubik(Metrics.labelSize))
                .foregroundStyle(Palette.white)
                .position(x: width / 2, y: Metrics.labelY)

            sprite
                .position(x: width / 2, y: Metrics.spriteCenterY)

            status
                .position(x: width / 2, y: Metrics.buttonCenterY)
        }
        .frame(width: width, height: Metrics.contentHeight)
    }

    @ViewBuilder
    private var sprite: some View {
        switch state {
        case .waiting, .ready:
            ChibiSprite(index: 0, progress: 0, direction: 1)

        case .injecting:
            if let start = animationStart {
                TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { context in
                    let elapsed = max(0, context.date.timeIntervalSince(start))
                    let frame = SpriteTimeline.frame(elapsed: elapsed)
                    ChibiSprite(
                        index: frame.index,
                        progress: frame.progress,
                        direction: SpriteTimeline.direction(elapsed: elapsed)
                    )
                }
            } else {
                ChibiSprite(index: 0, progress: 0, direction: 1)
            }

        case .injected:
            ChibiSprite(index: frozenSprite, progress: 0, direction: 1)
        }
    }

    @ViewBuilder
    private var status: some View {
        switch state {
        case .waiting:
            WaveText(text: "waiting for csgo")

        case .ready:
            Button {
                startInject()
            } label: {
                Text("inject")
                    .font(.rubik(Metrics.injectSize))
            }
            .buttonStyle(InjectButtonStyle())

        case .injecting:
            WaveText(text: "injecting")

        case .injected:
            Button {
                reset()
            } label: {
                if let start = injectedStart {
                    PulseText(text: "injected", start: start)
                } else {
                    Text("injected")
                        .font(.rubik(Metrics.injectSize))
                        .foregroundStyle(Palette.white)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private func startInject() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        let start = Date()
        animationStart = start
        state = .injecting

        // Demo stand-in for ManualMapDll + wait for the sprite cycle to settle.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            guard self.state == .injecting else { return }

            let elapsed = Date().timeIntervalSince(start)
            self.frozenSprite = SpriteTimeline.frame(elapsed: elapsed).index
            self.animationStart = nil
            self.injectedStart = Date()
            self.state = .injected
        }
    }

    private func reset() {
        state = .ready
        injectedStart = nil
    }
}
