import Foundation

// MARK: - PromotionDelegate

/// Callbacks fired by the SDK back to the host app.
/// All methods have default empty implementations.
public protocol PromotionDelegate: AnyObject {

    /// Promotion page loaded and is visible
    func promotionDidLoad(promoId: String)

    /// User completed the promotion
    func promotionDidComplete(promoId: String, reward: [String: Any]?)

    /// User dismissed the promotion
    func promotionDidClose(promoId: String)

    /// Promotion failed to load
    func promotionDidFail(promoId: String, error: PromotionError)

    /// Raw event passthrough — all SecondStreet events
    func promotionDidReceiveEvent(promoId: String, event: String, data: [String: Any]?)
}

/// Default empty implementations — override only what you need
public extension PromotionDelegate {
    func promotionDidLoad(promoId: String) {}
    func promotionDidComplete(promoId: String, reward: [String: Any]?) {}
    func promotionDidClose(promoId: String) {}
    func promotionDidFail(promoId: String, error: PromotionError) {}
    func promotionDidReceiveEvent(promoId: String, event: String, data: [String: Any]?) {}
}

// MARK: - PromotionError

public enum PromotionError: Error {
    case networkError(String)
    case invalidPromotion(String)
    case unknown(String)

    public var message: String {
        switch self {
        case .networkError(let msg):     return msg
        case .invalidPromotion(let msg): return msg
        case .unknown(let msg):          return msg
        }
    }
}
