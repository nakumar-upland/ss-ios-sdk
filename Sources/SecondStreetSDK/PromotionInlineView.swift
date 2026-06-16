import UIKit
import WebKit

// MARK: - PromotionInlineView

/// A self-sizing WebView that renders a promotion inline in any layout.
/// Add it to your view hierarchy like any UIView.
public class PromotionInlineView: UIView {

    // MARK: - Properties

    private var webView: WKWebView!
    private var loadingView: UIActivityIndicatorView!
    private var heightConstraint: NSLayoutConstraint!

    weak var delegate: PromotionDelegate?
    private var promoId: String = ""

    // MARK: - Init

    public init(config: PromotionConfig, delegate: PromotionDelegate? = nil) {
        self.delegate = delegate
        self.promoId  = config.promoId
        super.init(frame: .zero)
        setupWebView()
        setupLoadingView()
        load(config: config)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    // MARK: - Setup

    private func setupWebView() {
        let contentController = WKUserContentController()
        contentController.add(self, name: "PromotionBridge")

        let webConfig = WKWebViewConfiguration()
        webConfig.userContentController = contentController

        webView = WKWebView(frame: .zero, configuration: webConfig)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        addSubview(webView)

        // Height constraint — will be updated after content loads
        heightConstraint = webView.heightAnchor.constraint(equalToConstant: 400)
        heightConstraint.isActive = true

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: topAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    private func setupLoadingView() {
        if #available(iOS 13.0, *) {
            loadingView = UIActivityIndicatorView(style: .medium)
        } else {
            loadingView = UIActivityIndicatorView(style: .gray)
        }
        loadingView.translatesAutoresizingMaskIntoConstraints = false
        loadingView.startAnimating()
        addSubview(loadingView)

        NSLayoutConstraint.activate([
            loadingView.centerXAnchor.constraint(equalTo: centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    private func load(config: PromotionConfig) {
        guard let url = config.buildUrl() else { return }
        webView.settings()
        webView.load(URLRequest(url: url))
    }

    // MARK: - Auto resize

    private func updateHeight() {
        webView.evaluateJavaScript("""
            Math.max(document.body.scrollHeight, document.documentElement.scrollHeight)
        """) { [weak self] result, _ in
            guard let self = self,
                  let height = result as? CGFloat,
                  height > 0 else { return }

            DispatchQueue.main.async {
                self.heightConstraint.constant = height
                self.layoutIfNeeded()
            }
        }
    }
}

// MARK: - WKWebView settings helper

private extension WKWebView {
    func settings() {
        configuration.preferences.javaScriptEnabled = true
        scrollView.bounces = false
    }
}

// MARK: - WKScriptMessageHandler (JS Bridge)

extension PromotionInlineView: WKScriptMessageHandler {
    public func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        guard
            let body    = message.body as? String,
            let data    = body.data(using: .utf8),
            let json    = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let event   = json["event"] as? String
        else { return }

        let payload = json["data"] as? [String: Any]

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            switch event {
            case "secondstreet:route:enter", "promotion_ready":
                self.loadingView.stopAnimating()
                self.delegate?.promotionDidLoad(promoId: self.promoId)

            case "secondstreet:form:submitted",
                 "secondstreet:formpage:submitted",
                 "promotion_complete":
                self.delegate?.promotionDidComplete(promoId: self.promoId, reward: payload)

            case "secondstreet:form:abandoned", "promotion_close":
                self.delegate?.promotionDidClose(promoId: self.promoId)

            default:
                self.delegate?.promotionDidReceiveEvent(
                    promoId: self.promoId,
                    event: event,
                    data: payload
                )
            }
        }
    }
}

// MARK: - WKNavigationDelegate

extension PromotionInlineView: WKNavigationDelegate {
    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loadingView.stopAnimating()
        updateHeight()
        delegate?.promotionDidLoad(promoId: promoId)
    }

    public func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        loadingView.stopAnimating()
        delegate?.promotionDidFail(
            promoId: promoId,
            error: .networkError(error.localizedDescription)
        )
    }
}
