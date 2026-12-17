import SwiftUI
import WebKit
import UIKit

@main
struct SnowbellsApp: App {
    var body: some Scene {
        WindowGroup {
            ZStack {
                Color(red: 9/255, green: 25/255, blue: 65/255).ignoresSafeArea()
                ChristmasScene()
            }
            .preferredColorScheme(.dark)
        }
    }
}

struct ChristmasScene: UIViewRepresentable {
    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        func userContentController(_ controller: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard message.frameInfo.isMainFrame, let event = message.body as? String else { return }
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
        let view = WKWebView(frame: .zero, configuration: config)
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

    func updateUIView(_ view: WKWebView, context: Context) {}
}
