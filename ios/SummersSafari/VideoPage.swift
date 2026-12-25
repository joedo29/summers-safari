import SwiftUI
import WebKit

/// The lessons whose video has played. Each plays once, until a grown-up brings them back.
enum Watched {
    static let key = "watched"
    static func ids(_ saved: String) -> [String] { saved.split(separator: " ").map(String.init) }
    private static var all: [String] { ids(UserDefaults.standard.string(forKey: key) ?? "") }
    static func has(_ lesson: String) -> Bool { all.contains(lesson) }
    static func set(_ lesson: String, _ watched: Bool) {
        let rest = all.filter { $0 != lesson }
        UserDefaults.standard.set((watched ? rest + [lesson] : rest).joined(separator: " "), forKey: key)
    }
}

/// One short video, started by a tap. It closes itself at the end, so nothing else is suggested.
struct VideoPage: View {
    let video: Video
    let lesson: String
    let color: Color
    let done: () -> Void
    @EnvironmentObject private var voice: Voice
    @State private var state: Stage
    @State private var started = false
    @State private var showPlayer = false
    enum Stage { case offer, playing, over, unavailable }

    init(video: Video, lesson: String, color: Color, done: @escaping () -> Void) {
        self.video = video; self.lesson = lesson; self.color = color; self.done = done
        // Coming back with the arrow doesn't play it again.
        _state = State(initialValue: Watched.has(lesson) ? .over : .offer)
    }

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
                GrownUpNote(text: "Watch it together: it plays only once. Or tap the arrow to save it for next time.")
            case .playing:
                ZStack {
                    Color.black
                    if showPlayer {
                        YouTubePlayer(video: video, started: { Watched.set(lesson, true); withAnimation { started = true } }) { ok in
                            // It broke off, so she can have another go next time.
                            if !ok { Watched.set(lesson, false) }
                            withAnimation { state = ok ? .over : .unavailable }
                        }
                    }
                    if !started {
                        color.overlay {
                            VStack(spacing: 14) {
                                ProgressView().controlSize(.large).tint(.white)
                                Text("Here it comes!").font(.system(size: 24, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                            }
                        }
                        .allowsHitTesting(false)
                        .transition(.opacity)
                    }
                }
                .aspectRatio(16 / 9, contentMode: .fit)
                .padding(.horizontal, -20)
                .task {
                    // Starting the web player can hold up the screen, so draw the cover first.
                    try? await Task.sleep(for: .milliseconds(150))
                    showPlayer = true
                    // If the phone won't start it by itself, uncover YouTube's own play button.
                    try? await Task.sleep(for: .seconds(20))
                    withAnimation { started = true }
                }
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
    let video: Video
    let started: () -> Void
    let ended: (_ ok: Bool) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(started, ended) }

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
        let part = ", start: \(video.start ?? 0), end: \(video.stop)"
        view.loadHTMLString("""
        <!doctype html><meta name="viewport" content="width=device-width,initial-scale=1">
        <meta name="referrer" content="strict-origin-when-cross-origin">
        <style>html,body{margin:0;height:100%;background:#000}#p{position:absolute;inset:0;width:100%;height:100%}</style>
        <div id="p"></div>
        <script>
        const tell = m => webkit.messageHandlers.player.postMessage(m)
        let ready = false, over = false, played = 0, moving = false
        const finish = () => { if (!over) { over = true; tell('ended') } }
        setTimeout(() => ready || tell('failed'), 12000)
        function onYouTubeIframeAPIReady() {
          new YT.Player('p', { videoId: '\(video.youtubeID)', host: 'https://www.youtube-nocookie.com',
            playerVars: { playsinline: 1, autoplay: 1, rel: 0, controls: 0, disablekb: 1, fs: 0, origin: '\(app)'\(part) },
            events: { onReady: e => { ready = true; e.target.playVideo()
                        // YouTube's own stop time can be missed, and a tap can start one of its suggestions,
                        // so watch the time in the video and the time spent playing.
                        setInterval(() => { if (e.target.getPlayerState() === 1) played += 0.25
                          // It says it is playing before there is a picture, so wait until time has moved.
                          if (!moving && e.target.getCurrentTime() > \(video.start ?? 0) + 0.5 && played >= 0.5) { moving = true; tell('playing') }
                          if (e.target.getCurrentTime() >= \(video.stop) || played > \(video.stop - (video.start ?? 0) + 8)) { e.target.pauseVideo(); finish() } }, 250) },
                      onStateChange: e => { if (e.data === 0) finish() },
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
        let started: () -> Void
        let ended: (Bool) -> Void
        init(_ started: @escaping () -> Void, _ ended: @escaping (Bool) -> Void) { self.started = started; self.ended = ended }

        func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
            let text = message.body as? String ?? ""
            if text == "playing" { started(); return }
            if text != "ended" { print("YouTube player: \(text)") }
            ended(text == "ended")
        }

        /// Links inside the player would lead out to YouTube, so a tap never opens one.
        func webView(_ view: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
            action.navigationType == .linkActivated || action.targetFrame == nil ? .cancel : .allow
        }
    }
}
