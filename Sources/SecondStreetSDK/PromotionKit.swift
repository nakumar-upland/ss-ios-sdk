import UIKit

// MARK: - PromotionKit

/// Main entry point for the SecondStreet iOS SDK.
///
/// Usage:
///
///     // Modal
///     PromotionKit.show(promoId: "123", from: self)
///
///     // Inline
///     let view = PromotionKit.inline(promoId: "123")
///     stackView.addArrangedSubview(view)
///
///     // Floating button
///     PromotionKit.attach(promoId: "123", to: self)
///
public final class PromotionKit {

    // MARK: - Show (Modal)

    /// Opens the promotion as a modal sheet.
    public static func show(
        promoId: String,
        from viewController: UIViewController,
        userId: String? = nil,
        token: String? = nil,
        baseUrl: String = "https://promos.secondstreet.com",
        heightPercent: Int = 100,
        delegate: PromotionDelegate? = nil
    ) {
        let config = PromotionConfig(
            promoId:       promoId,
            userId:        userId,
            token:         token,
            baseUrl:       baseUrl,
            mode:          .direct,
            heightPercent: heightPercent
        )
        show(config: config, from: viewController, delegate: delegate)
    }

    /// Opens the promotion using a full PromotionConfig.
    public static func show(
        config: PromotionConfig,
        from viewController: UIViewController,
        delegate: PromotionDelegate? = nil
    ) {
        let vc = PromotionViewController(config: config, delegate: delegate)

        if config.heightPercent < 100 {
            // Partial height — bottom sheet
            if #available(iOS 15.0, *) {
                if let sheet = vc.sheetPresentationController {
                    sheet.detents = [.large()]
                    sheet.prefersGrabberVisible = true
                }
            }
            vc.modalPresentationStyle = .pageSheet
        } else {
            vc.modalPresentationStyle = .fullScreen
        }

        viewController.present(vc, animated: true)
    }

    // MARK: - Inline

    /// Returns a self-sizing view that renders the promotion inline.
    /// Add it to any UIView or UIStackView.
    public static func inline(
        promoId: String,
        userId: String? = nil,
        token: String? = nil,
        baseUrl: String = "https://promos.secondstreet.com",
        delegate: PromotionDelegate? = nil
    ) -> PromotionInlineView {
        let config = PromotionConfig(
            promoId: promoId,
            userId:  userId,
            token:   token,
            baseUrl: baseUrl
        )
        return PromotionInlineView(config: config, delegate: delegate)
    }

    // MARK: - Attach (Floating Button)

    /// Attaches a floating action button to the view controller.
    /// Tapping it opens the promotion as a modal.
    public static func attach(
        promoId: String,
        to viewController: UIViewController,
        userId: String? = nil,
        token: String? = nil,
        baseUrl: String = "https://promos.secondstreet.com",
        icon: String = "🎁",
        label: String? = nil,
        buttonColor: UIColor? = nil,
        heightPercent: Int = 90,
        delegate: PromotionDelegate? = nil
    ) {
        let config = PromotionConfig(
            promoId:       promoId,
            userId:        userId,
            token:         token,
            baseUrl:       baseUrl,
            mode:          .floatingButton(icon: icon, label: label, buttonColor: buttonColor),
            heightPercent: heightPercent
        )
        attach(config: config, to: viewController, delegate: delegate)
    }

    /// Attaches a floating button using a full PromotionConfig.
    public static func attach(
        config: PromotionConfig,
        to viewController: UIViewController,
        delegate: PromotionDelegate? = nil
    ) {
        guard case .floatingButton(let icon, let label, let buttonColor) = config.mode else {
            show(config: config, from: viewController, delegate: delegate)
            return
        }

        let fab = PromotionFloatingButton(
            icon:        icon,
            label:       label,
            buttonColor: buttonColor ?? config.accentColor
        )
        fab.translatesAutoresizingMaskIntoConstraints = false
        viewController.view.addSubview(fab)

        // Pin to bottom right
        NSLayoutConstraint.activate([
            fab.trailingAnchor.constraint(
                equalTo: viewController.view.safeAreaLayoutGuide.trailingAnchor,
                constant: -16
            ),
            fab.bottomAnchor.constraint(
                equalTo: viewController.view.safeAreaLayoutGuide.bottomAnchor,
                constant: -16
            )
        ])

        fab.onTap = {
            show(config: config, from: viewController, delegate: delegate)
        }
    }
}
