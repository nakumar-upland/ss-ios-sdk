import UIKit

// MARK: - PromotionConfig

/// Configuration for a SecondStreet promotion.
public struct PromotionConfig {

    /// The promotion ID from your platform
    public let promoId: String

    /// Optional user ID to pass into the promotion
    public let userId: String?

    /// Optional auth token for SSO
    public let token: String?

    /// Your platform base URL
    public let baseUrl: String

    /// How the promotion is presented
    public let mode: PromotionMode

    /// Height as percentage of screen (100 = full, 90 = 90%)
    public let heightPercent: Int

    /// Accent color for UI elements (close button etc)
    public let accentColor: UIColor

    public init(
        promoId: String,
        userId: String? = nil,
        token: String? = nil,
        baseUrl: String = "https://promos.secondstreet.com",
        mode: PromotionMode = .direct,
        heightPercent: Int = 100,
        accentColor: UIColor = .systemBlue
    ) {
        self.promoId       = promoId
        self.userId        = userId
        self.token         = token
        self.baseUrl       = baseUrl
        self.mode          = mode
        self.heightPercent = heightPercent
        self.accentColor   = accentColor
    }

    /// Builds the full promotion URL
    public func buildUrl() -> URL? {
        var urlString = "\(baseUrl)/embed/\(promoId)/"
        var params: [String] = []
        if let userId = userId { params.append("userId=\(userId)") }
        if let token  = token  { params.append("token=\(token)") }
        if !params.isEmpty { urlString += "?\(params.joined(separator: "&"))" }
        return URL(string: urlString)
    }
}

// MARK: - PromotionMode

/// Controls how the promotion is surfaced to the user.
public enum PromotionMode {

    /// Opens the promotion WebView immediately
    case direct

    /// Renders a floating action button — tap opens promotion
    case floatingButton(
        icon: String = "🎁",
        label: String? = nil,
        buttonColor: UIColor? = nil
    )
}
