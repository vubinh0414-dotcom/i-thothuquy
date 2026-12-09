import SwiftUI
import UIKit
import WebKit

/// Phục vụ các file giao diện web nằm trong thư mục Web của app qua địa chỉ app://local/...
final class AppSchemeHandler: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else {
            urlSchemeTask.didFailWithError(URLError(.badURL))
            return
        }
        var rel = String(url.path.dropFirst())
        if rel.isEmpty { rel = "index.html" }
        let ns = rel as NSString
        let ext = ns.pathExtension
        let name = ns.deletingPathExtension
        guard let fileURL = Bundle.main.url(forResource: name, withExtension: ext.isEmpty ? nil : ext, subdirectory: "Web"),
              let data = try? Data(contentsOf: fileURL) else {
            let resp = HTTPURLResponse(url: url, statusCode: 404, httpVersion: "HTTP/1.1", headerFields: nil)!
            urlSchemeTask.didReceive(resp)
            urlSchemeTask.didFinish()
            return
        }
        let headers = ["Content-Type": Self.mime(ext), "Content-Length": "\(data.count)", "Cache-Control": "no-cache"]
        let resp = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: headers)!
        urlSchemeTask.didReceive(resp)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}

    static func mime(_ ext: String) -> String {
        switch ext.lowercased() {
        case "html": return "text/html; charset=utf-8"
        case "js": return "text/javascript; charset=utf-8"
        case "json": return "application/json"
        case "css": return "text/css; charset=utf-8"
        case "png": return "image/png"
        case "svg": return "image/svg+xml"
        default: return "application/octet-stream"
        }
    }
}

/// Nhận tin nhắn từ trang web: "ready" (đã tải xong) và "haptic" (rung nhẹ khi chuyển tab).
final class Bridge: NSObject, WKScriptMessageHandler {
    var onReady: (() -> Void)?
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let type = body["type"] as? String else { return }
        switch type {
        case "ready": onReady?()
        case "haptic": haptic.impactOccurred()
        default: break
        }
    }
}

final class WebModel: ObservableObject {
    let webView: WKWebView
    private let bridge = Bridge()
    private var ready = false

    init() {
        let cfg = WKWebViewConfiguration()
        cfg.setURLSchemeHandler(AppSchemeHandler(), forURLScheme: "app")
        cfg.userContentController.add(bridge, name: "native")
        webView = WKWebView(frame: .zero, configuration: cfg)
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = true
        bridge.onReady = { [weak self] in
            self?.ready = true
            self?.flush()
        }
        if let url = URL(string: "app://local/index.html") {
            webView.load(URLRequest(url: url))
        }
    }

    /// Chuyển các tin trong hàng chờ vào giao diện, thành công rồi mới xóa khỏi hàng chờ.
    func flush() {
        guard ready else { return }
        let items = Store.load()
        guard !items.isEmpty else { return }
        let payload: [[String: Any]] = items.map {
            ["id": "n" + $0.id.uuidString, "text": $0.text, "ts": Int($0.date.timeIntervalSince1970 * 1000)]
        }
        guard let data = try? JSONSerialization.data(withJSONObject: payload),
              let json = String(data: data, encoding: .utf8) else { return }
        webView.evaluateJavaScript("typeof ingestPending === 'function' ? ingestPending(\(json)) : -1") { result, _ in
            if let n = result as? Int, n >= 0 {
                Store.remove(ids: items.map { $0.id })
            }
        }
    }
}

struct WebHost: UIViewRepresentable {
    let model: WebModel
    func makeUIView(context: Context) -> WKWebView { model.webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
