import UIKit
import WebKit

// MARK: - PromotionViewController

internal class PromotionViewController: UIViewController {

    // MARK: - Properties

    private let config: PromotionConfig
    weak var delegate: PromotionDelegate?

    private var webView: WKWebView!
    private var loadingView: UIActivityIndicatorView!
    private var errorLabel: UILabel!
    private var closeButton: UIButton!

    // MARK: - Init

    init(config: PromotionConfig, delegate: PromotionDelegate?) {
        self.config   = config
        self.delegate = delegate
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupWebView()
        setupLoadingView()
        setupErrorView()
        setupCloseButton()
        loadPromotion()
    }

    // MARK: - Setup

    private func setupWebView() {
        let contentController = WKUserContentController()
        contentController.add(self, name: "PromotionBridge")

        let webConfig = WKWebViewConfiguration()
        webConfig.userContentController = contentController

        webView = WKWebView(frame: .zero, configuration: webConfig)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.alpha = 0
        view.addSubview(webView)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func setupLoadingView() {
        if #available(iOS 13.0, *) {
            loadingView = UIActivityIndicatorView(style: .large)
        } else {
            loadingView = UIActivityIndicatorView(style: .whiteLarge)
            loadingView.color = .gray
        }
        loadingView.translatesAutoresizingMaskIntoConstraints = false
        loadingView.startAnimating()
        view.addSubview(loadingView)

        NSLayoutConstraint.activate([
            loadingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func setupErrorView() {
        errorLabel = UILabel()
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.textAlignment = .center
        errorLabel.textColor     = .gray
        errorLabel.numberOfLines = 0
        errorLabel.font          = .systemFont(ofSize: 16)
        errorLabel.isHidden      = true
        view.addSubview(errorLabel)

        NSLayoutConstraint.activate([
            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func setupCloseButton() {
        closeButton = UIButton(type: .system)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor       = .white
        closeButton.backgroundColor = config.accentColor
        closeButton.layer.cornerRadius = 20
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)
        view.bringSubviewToFront(closeButton)

        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            closeButton.widthAnchor.constraint(equalToConstant: 40),
            closeButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    // MARK: - Load

    private func loadPromotion() {
        guard let url = config.buildUrl() else {
            showError("Invalid promotion URL.")
            return
        }
        let request = URLRequest(url: url)
        webView.load(request)
    }

    // MARK: - Actions

    @objc private func closeTapped() {
        delegate?.promotionDidClose(promoId: config.promoId)
        dismiss(animated: true)
    }

    // MARK: - Helpers

    private func showError(_ message: String) {
        loadingView.stopAnimating()
        webView.alpha    = 0
        errorLabel.text  = message
        errorLabel.isHidden = false
    }
}

// MARK: - WKScriptMessageHandler (JS Bridge)

extension PromotionViewController: WKScriptMessageHandler {
    public func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        guard
            let body = message.body as? String,
            let data = body.data(using: .utf8),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let event = json["event"] as? String
        else { return }

        let payload = json["data"] as? [String: Any]

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let promoId = self.config.promoId

            switch event {
            case "secondstreet:route:enter", "promotion_ready":
                self.loadingView.stopAnimating()
                UIView.animate(withDuration: 0.3) { self.webView.alpha = 1 }
                self.delegate?.promotionDidLoad(promoId: promoId)

            case "secondstreet:form:submitted",
                 "secondstreet:formpage:submitted",
                 "promotion_complete":
                self.delegate?.promotionDidComplete(promoId: promoId, reward: payload)
                self.dismiss(animated: true)

            case "secondstreet:form:abandoned", "promotion_close":
                self.delegate?.promotionDidClose(promoId: promoId)
                self.dismiss(animated: true)

            case "secondstreet:formpage:error", "promotion_error":
                self.delegate?.promotionDidFail(
                    promoId: promoId,
                    error: .unknown(event)
                )

            default:
                self.delegate?.promotionDidReceiveEvent(
                    promoId: promoId,
                    event: event,
                    data: payload
                )
            }
        }
    }
}

// MARK: - WKNavigationDelegate

extension PromotionViewController: WKNavigationDelegate {
    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loadingView.stopAnimating()
        UIView.animate(withDuration: 0.3) { self.webView.alpha = 1 }
        delegate?.promotionDidLoad(promoId: config.promoId)
    }

    public func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        showError("Could not load promotion.\nPlease check your connection.")
        delegate?.promotionDidFail(
            promoId: config.promoId,
            error: .networkError(error.localizedDescription)
        )
    }
}
