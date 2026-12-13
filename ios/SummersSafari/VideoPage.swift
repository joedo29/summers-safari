import SwiftUI
import WebKit

/// One short video, started by a tap. It closes itself at the end, so nothing else is suggested.
struct VideoPage: View {
    let video: Video
    let color: Color
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var state = Stage.offer
    enum Stage { case offer, playing, over, unavailable }

    var body: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 0)
            switch state {
            case .offer:
                Pip().frame(maxHeight: 220)
                Button {
                    voice.stopAll()
                    state = .playing
                } label: {
                    VStack(spacing: 12) {
                        Image(systemName: "play.circle.fill").font(.system(size: 92))
                        Text(video.title).font(.system(size: 28, weight: .heavy, design: .rounded))
                        Text(video.from).font(.system(size: 17, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(.white).multilineTextAlignment(.center)
                    .padding(24).frame(maxWidth: .infinity)
                    .background(color, in: RoundedRectangle(cornerRadius: 36))
                    .overlay(RoundedRectangle(cornerRadius: 36).strokeBorder(.white, lineWidth: 7))
                }
                .buttonStyle(Squish())
                GrownUpNote(text: "Watch it together and talk about what you see. Or tap the arrow to skip it.")
            case .playing:
                YouTubePlayer(id: video.youtubeID) { ok in withAnimation { state = ok ? .over : .unavailable } }
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .padding(.horizontal, -20)
                GrownUpNote(text: "Sing and move along together. Tap the arrow to stop early.")
            case .over:
                Pip(mood: .cheer).frame(maxHeight: 300)
                Caption(text: "All done!")
            case .unavailable:
                Pip().frame(maxHeight: 300)
                GrownUpNote(text: "The video can't play right now. It needs an internet connection. Tap the arrow to go on.")
            }
            Spacer(minLength: 0)
        }
        .onAppear(perform: done)
    }
}

struct YouTubePlayer: UIViewRepresentable {
    let id: String
    let ended: (_ ok: Bool) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(ended) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .nonPersistent()
        config.userContentController.add(context.coordinator, name: "player")
        let view = WKWebView(frame: .zero, configuration: config)
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.isScrollEnabled = false
        view.navigationDelegate = context.coordinator
        // YouTube refuses to play without knowing which app is asking (error 153).
        let app = "https://" + (Bundle.main.bundleIdentifier ?? "app").lowercased()
        view.loadHTMLString("""
        <!doctype html><meta name="viewport" content="width=device-width,initial-scale=1">
        <meta name="referrer" content="strict-origin-when-cross-origin">
        <style>html,body{margin:0;height:100%;background:#000}#p{position:absolute;inset:0;width:100%;height:100%}</style>
        <div id="p"></div>
        <script>
        const tell = m => webkit.messageHandlers.player.postMessage(m)
        let ready = false
        setTimeout(() => ready || tell('failed'), 12000)
        function onYouTubeIframeAPIReady() {
          new YT.Player('p', { videoId: '\(id)', host: 'https://www.youtube-nocookie.com',
            playerVars: { playsinline: 1, autoplay: 1, rel: 0, origin: '\(app)' },
            events: { onReady: e => { ready = true; e.target.playVideo() },
                      onStateChange: e => e.data === 0 && tell('ended'),
                      onError: e => tell('failed ' + e.data) } })
        }
        </script>
        <script src="https://www.youtube.com/iframe_api" onerror="tell('failed')"></script>
        """, baseURL: URL(string: app))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    static func dismantleUIView(_ view: WKWebView, coordinator: Coordinator) {
        view.configuration.userContentController.removeScriptMessageHandler(forName: "player")
        view.loadHTMLString("", baseURL: nil)
    }

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        let ended: (Bool) -> Void
        init(_ ended: @escaping (Bool) -> Void) { self.ended = ended }

        func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
            let text = message.body as? String ?? ""
            if text != "ended" { print("YouTube player: \(text)") }
            ended(text == "ended")
        }

        /// Links inside the player would lead out to YouTube, so a tap never opens one.
        func webView(_ view: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
            action.navigationType == .linkActivated || action.targetFrame == nil ? .cancel : .allow
        }
    }
}
