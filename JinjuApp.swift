import SwiftUI
import WebKit

struct WebView: NSViewRepresentable {
    let htmlURL: URL

    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.preferences.setValue(true, forKey: "developerExtrasEnabled")
        config.preferences.setValue(true, forKey: "fullScreenEnabled")
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.setValue(false, forKey: "drawsBackground")
        webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}
}

@main
struct JinjuApp: App {
    var body: some Scene {
        WindowGroup {
            if let url = Bundle.main.url(forResource: "jinju", withExtension: "html") {
                WebView(htmlURL: url)
            }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 1000, height: 700)
        .windowToolbarStyle(.unified(showsTitle: false))
    }

    init() {
        NSWindow.allowsAutomaticWindowTabbing = false
    }
}
