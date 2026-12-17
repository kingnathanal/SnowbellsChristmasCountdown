import SwiftUI
import WebKit
import UIKit
import AVFoundation

@main
struct SnowbellsApp: App {
    var body: some Scene {
        WindowGroup {
            ZStack {
                Color(red: 9/255, green: 25/255, blue: 65/255).ignoresSafeArea()
                GeometryReader { geometry in
                    ChristmasScene(insets: geometry.safeAreaInsets)
                        .ignoresSafeArea(.container, edges: [.horizontal, .bottom])
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}

struct ChristmasScene: UIViewRepresentable {
    let insets: EdgeInsets

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        // Let the canvas fill the web view while keeping controls inside
        // SwiftUI's original safe bounds, including after window resizing.
        private var margins = ""
        @MainActor func updateMargins(_ insets: EdgeInsets, in view: WKWebView) {
            let side = max(insets.leading, insets.trailing)
            let next = """
            document.documentElement.style.setProperty('--app-side', '\(side)px');
            document.documentElement.style.setProperty('--app-bottom', '\(insets.bottom)px');
            """
            guard next != margins else { return }
            margins = next
            if !view.isLoading { view.evaluateJavaScript(next, completionHandler: nil) }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.evaluateJavaScript(margins, completionHandler: nil)
        }

        private let bells = BellAudio()
        @MainActor func attachAudio(to view: WKWebView) { bells.view = view }

        func userContentController(_ controller: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard message.frameInfo.isMainFrame else { return }
            if let note = message.body as? [String: Any],
               let pitch = note["pitch"] as? Int, let music = note["music"] as? Bool {
                bells.play(pitch, music: music)
                return
            }
            guard let event = message.body as? String else { return }
            switch event {
            case "snowman": UINotificationFeedbackGenerator().notificationOccurred(.success)
            case "chime": UISelectionFeedbackGenerator().selectionChanged()
            default: break
            }
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            decisionHandler(navigationAction.request.url?.isFileURL == true ? .allow : .cancel)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            webView.reload()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.userContentController.add(context.coordinator, name: "snowbells")
        config.userContentController.addUserScript(WKUserScript(
            source: "window.snowbellsNativeAudio = true",
            injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let view = WKWebView(frame: .zero, configuration: config)
        context.coordinator.attachAudio(to: view)
        view.navigationDelegate = context.coordinator
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.scrollView.bounces = false
        view.isOpaque = false
        guard let page = Bundle.main.url(forResource: "index", withExtension: "html") else {
            preconditionFailure("Missing bundled countdown")
        }
        view.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        context.coordinator.updateMargins(insets, in: view)
    }
}

// Keep the web page in charge of musical timing. Render the notes locally so
// iOS can manage Silent Mode without depending on WebKit's audio context.
// Queue confinement protects the engine and buffers. The web view is
// isolated separately by the main actor and never touched from audioQueue.
private final class BellAudio: NSObject, @unchecked Sendable {
    // Serialize engine lifecycle, buffers and playback. Never wait for the
    // audio session from WebKit's main-thread message handler.
    private let audioQueue = DispatchQueue(label: "dev.williambritton.snowbells.audio",
                                           qos: .userInitiated)
    // Cancel stale notes immediately, even while setActive is blocking the
    // audio queue. Never hold this lock across audio or UIKit calls.
    private let lifecycleLock = NSLock()
    private var generation: UInt = 0
    private var inactive = false

    private func ticket() -> UInt? {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }
        return inactive ? nil : generation
    }

    private let session = AVAudioSession.sharedInstance()
    private var engine: AVAudioEngine?
    private var voices: [AVAudioPlayerNode] = []
    private var buffers: [Int: AVAudioPCMBuffer] = [:]
    private let pitches: [Double] = [523, 587, 659, 698, 784, 880, 988, 1047]
    private var interrupted = false
    @MainActor weak var view: WKWebView?

    override init() {
        super.init()
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(resigning), name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(becameActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(routeChanged), name: AVAudioSession.routeChangeNotification, object: session)
        center.addObserver(self, selector: #selector(interruption), name: AVAudioSession.interruptionNotification, object: session)
        center.addObserver(self, selector: #selector(reset), name: AVAudioSession.mediaServicesWereResetNotification, object: session)
    }

    private func invalidate(inactive: Bool? = nil, interrupted: Bool? = nil) {
        lifecycleLock.lock()
        defer { lifecycleLock.unlock() }
        generation &+= 1
        if let inactive { self.inactive = inactive }
        // Enqueue cleanup before the new generation can submit notes.
        audioQueue.async { [weak self] in
            if let interrupted { self?.interrupted = interrupted }
            self?.discardEngine()
        }
    }

    @objc private func reset() { invalidate() }
    @objc private func resigning() { invalidate(inactive: true) }
    @objc private func becameActive() { invalidate(inactive: false, interrupted: false) }

    @objc private func interruption(_ note: Notification) {
        guard let value = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt else { return }
        invalidate(interrupted: value == AVAudioSession.InterruptionType.began.rawValue)
    }

    @objc private func routeChanged(_ note: Notification) {
        guard let value = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: value),
              reason == .oldDeviceUnavailable || reason == .newDeviceAvailable else { return }
        reset()
        if reason == .oldDeviceUnavailable {
            DispatchQueue.main.async { [weak self] in
                self?.view?.evaluateJavaScript("window.dispatchEvent(new Event('snowbells-disconnect'))", completionHandler: nil)
            }
        }
    }

    private func discardEngine() {
        dispatchPrecondition(condition: .onQueue(audioQueue))
        engine?.stop()
        voices.removeAll()
        engine = nil
    }

    private func start(for request: UInt) throws {
        dispatchPrecondition(condition: .onQueue(audioQueue))
        // Activate lazily on the next note after Control Center or a route change.
        if session.category != .ambient { try session.setCategory(.ambient) }
        try session.setActive(true)
        guard ticket() == request else { return }
        let next = AVAudioEngine()
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        let nodes = (0..<8).map { _ in AVAudioPlayerNode() }
        for node in nodes {
            next.attach(node)
            next.connect(node, to: next.mainMixerNode, format: format)
        }
        try next.start()
        engine = next
        voices = nodes
    }

    private func sound(_ pitch: Int, music: Bool) -> AVAudioPCMBuffer? {
        dispatchPrecondition(condition: .onQueue(audioQueue))
        let key = pitch + (music ? pitches.count : 0)
        if let cached = buffers[key] { return cached }
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        let duration = music ? 0.85 : 0.7
        let frames = AVAudioFrameCount(duration * format.sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames),
              let samples = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = frames
        let omega = 2 * Double.pi * pitches[pitch]
        for i in 0..<Int(frames) {
            let t = Double(i) / format.sampleRate
            let phase = omega * t
            let decay = exp(-7 * t / duration)
            let harmonics = sin(2 * phase) * 0.25 + sin(3.01 * phase) * 0.11 * decay
            let envelope = min(1, t / 0.012) * decay
            samples[i] = Float((sin(phase) + harmonics * decay) * envelope * (music ? 0.08 : 0.14))
        }
        buffers[key] = buffer
        return buffer
    }

    @MainActor
    func play(_ pitch: Int, music: Bool) {
        guard UIApplication.shared.applicationState == .active, let request = ticket() else { return }
        audioQueue.async { [weak self] in
            self?.playOnAudioQueue(pitch, music: music, request: request)
        }
    }

    private func playOnAudioQueue(_ pitch: Int, music: Bool, request: UInt) {
        dispatchPrecondition(condition: .onQueue(audioQueue))
        guard pitches.indices.contains(pitch), !interrupted, ticket() == request else { return }
        do {
            if engine?.isRunning != true {
                discardEngine()
                try start(for: request)
            }
            guard ticket() == request, let buffer = sound(pitch, music: music) else { return }
            // Rotate through eight overlapping notes without accumulating nodes.
            let node = voices.removeFirst()
            voices.append(node)
            node.stop()
            node.scheduleBuffer(buffer)
            if engine?.isRunning == true, ticket() == request { node.play() }
        } catch {
            discardEngine()
            NSLog("Snowbells audio will retry on the next note: %@", error.localizedDescription)
        }
    }
}
