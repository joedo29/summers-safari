import SwiftUI

/// Everything is designed for a screen 844 points tall, like an iPhone. On an iPad or a Mac this draws
/// the same design on a wider page and scales it up, so words, buttons and games all grow together.
struct FitScreen<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.displayScale) private var sharpness

    var body: some View {
        if UIDevice.current.userInterfaceIdiom == .phone { content } else {
            GeometryReader { box in
                let edge = box.safeAreaInsets
                let width = box.size.width + edge.leading + edge.trailing, height = box.size.height + edge.top + edge.bottom
                let fit = max(0.1, min(height / 844, width / 390))
                content
                    .environment(\.fit, fit)
                    .environment(\.page, width > height ? .wide : .tall)
                    // Words are drawn at their final size, so they stay sharp.
                    .environment(\.displayScale, sharpness * fit)
                    .safeAreaPadding(EdgeInsets(top: edge.top / fit, leading: edge.leading / fit, bottom: edge.bottom / fit, trailing: edge.trailing / fit))
                    .frame(width: width / fit, height: height / fit)
                    .scaleEffect(fit, anchor: .topLeading)
                    .frame(width: width, height: height, alignment: .topLeading)
                    .ignoresSafeArea()
            }
            .ignoresSafeArea(.keyboard)
        }
    }
}

/// The shape of the page: an iPhone, or an iPad or Mac window that is taller or wider.
enum PageShape { case phone, tall, wide }

private struct FitKey: EnvironmentKey { static let defaultValue: CGFloat = 1 }
private struct PageKey: EnvironmentKey { static let defaultValue = PageShape.phone }
extension EnvironmentValues {
    /// How much the page is scaled up.
    var fit: CGFloat { get { self[FitKey.self] } set { self[FitKey.self] = newValue } }
    var page: PageShape { get { self[PageKey.self] } set { self[PageKey.self] = newValue } }
}
