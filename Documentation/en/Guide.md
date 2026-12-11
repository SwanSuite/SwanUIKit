# SwanUIKit features

Add the `SwanUIKit` product to your SwiftPM target. The examples use `UIKit` and `SwanUIKit`. The library requires iOS 15 or tvOS 15.

```swift
import UIKit
import SwanUIKit
```

## View configuration and Auto Layout

Chaining methods mutate the receiver and return it for further configuration. Use `autolayout()` on a type to create a view, or on an existing view to disable autoresizing-mask constraints. Call `activate()` on an array of constraints.

```swift
@MainActor
func installForm(in parent: UIView) {
    let title = UILabel()
        .text("Profile")
        .font(.preferredFont(forTextStyle: .headline))
        .textColor(.label)
        .numberOfLines(0)
        .textAlignment(.natural)

    let field = UITextField()
        .placeholder("Name")
        .borderStyle(.roundedRect)
        .autocorrectionType(.no)
        .returnKeyType(.done)

    let button = UIButton().configure { configuration in
        configuration.title = "Save"
        configuration.image = UIImage(systemName: "checkmark")
    }

    let stack = UIStackView.autolayout()
        .arrangedSubviews([title, field, button])
        .axis(.vertical)
        .alignment(.fill)
        .distribution(.fill)
        .spacing(12)

    parent.addSubview(stack)
    let guide = parent.safeAreaLayoutGuide
    [
        stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
        stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
        stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -16)
    ].activate()
}
```

## Media views and controls

The image view helpers configure images, highlighting and SF Symbols. Set the current progress and start or stop the spinner with UIKit. Switch chaining is available on iOS.

```swift
@MainActor
func makeStatusViews() -> [UIView] {
    let icon = UIImageView()
        .image(UIImage(systemName: "star"))
        .highlightedImage(UIImage(systemName: "star.fill"))
        .symbolConfiguration(.init(pointSize: 24))
        .isHighlighted(true)
        .contentMode(.scaleAspectFit)
        .tintColor(.systemOrange)

    let spinner = UIActivityIndicatorView()
        .style(.medium)
        .color(.systemBlue)
        .hidesWhenStopped(true)
    spinner.startAnimating()

    let progress = UIProgressView()
        .progressTintColor(.systemBlue)
        .trackTintColor(.systemGray)
    progress.setProgress(0.5, animated: true)

    #if os(iOS)
    let toggle = UISwitch().onTintColor(.systemGreen).thumbTintColor(.white).set(on: true)
    return [icon, spinner, progress, toggle]
    #else
    return [icon, spinner, progress]
    #endif
}
```

## Appearance, insets and corners

Configure appearance early, before the views enter a window. The appearance proxy supports the dynamic properties shown below. `contentInsets` adjusts label drawing and measurement and can affect intrinsic sizing. Use layout margins or constraints for subview layout. `textRectInsets` adjusts the display and editing rectangles of a text field. `UIRoundedView` masks the selected corners.

```swift
final class BadgeLabel: UILabel {}

@MainActor
func configureAppearance() {
    BadgeLabel.appearance { badge in
        badge.backgroundColor = UIColor(white: 0.9, alpha: 1)
        badge.cornerRadius = 8
        badge.borderWidth = 1
        badge.borderColor = .separator
        badge._clipsToBounds = true
        badge.contentInsets = .init(top: 4, left: 8, bottom: 4, right: 8)
    }

    UITextField.appearance { field in
        field.textRectInsets = .init(top: 4, left: 12, bottom: 4, right: 12)
    }
}

@MainActor
func makeBadgeAndCard() -> (UILabel, UIRoundedView) {
    let badge = BadgeLabel().text("New").contentInsets(horizontal: 10, vertical: 4)
    let card = UIRoundedView.autolayout().backgroundColor(UIColor(white: 0.9, alpha: 1))
    card.corners = [.topLeft, .topRight]
    card.cornerRadius = 16
    return (badge, card)
}
```

## Colors and adaptive shadows

Use hexadecimal RGB or 8-bit channels to create colors. `UIColor.random` generates a random RGB color and `isDark` gives a quick brightness estimate. Shadows are available on iOS 17 and tvOS 17. Pass fixed settings to `shadow(...)` or `shadow(_:)`, or use `shadow(resolving:)` to recalculate the whole configuration when the interface style changes. `spread` expands the shadow path before blur. The shadow layer sits beside the view’s layer, so content clipping can stay enabled. An ancestor can still clip the shadow.

```swift
@MainActor
func makeCard() -> UIView {
    let accent = UIColor(rgb: 0x2858A0)
    let border = UIColor(r: 40, g: 88, b: 160, a: 0.3)
    let card = UIView.autolayout()
        .backgroundColor(UIColor(white: 0.9, alpha: 1))
        .cornerRadius(16)
        .borderWidth(1)
        .borderColor(border)
        .tintColor(accent)
        .clipsToBounds(true)

    if #available(iOS 17, tvOS 17, *) {
        card.shadow(resolving: { traits in
            if traits.userInterfaceStyle == .dark {
                return .init(radius: 5, color: { _ in .white }, opacity: 0.25, spread: 7)
            }
            return .init(radius: 8, opacity: 0.5, offset: CGSize(width: 0, height: 4))
        })
    }

    return card
}
```

## Image resizing, backgrounds and pixel cache

Image sizes are in points. `resized` renders at the exact requested size and uses the source scale when `scale` is zero. `scaled` preserves aspect ratio for fit and fill. With fill, the result can exceed the target bounds on one axis. Use `withSolidBackground` to center an image on an opaque canvas. `UIImage.Pixel` returns a cached solid image of one point per side. Pass the receiving view’s traits for dynamic colors and request the image again when those traits change. `UIImage.cost` exposes a byte estimate for SwanCore caches.

```swift
@MainActor
func showImage(_ source: UIImage, in preview: UIImageView) {
    let size = CGSize(width: 160, height: 120)
    let resized = source.resized(size, scale: 2)
    let fitted = source.scaled(to: size, mode: .scaleAspectFit)
    let filled = source.scaled(to: size, mode: .scaleAspectFill)
    let thumbnail = fitted.withSolidBackground(color: .white, canvasSize: size)
    preview.image = thumbnail
    print(resized.size, filled.size, thumbnail.cost)
}

@MainActor
func updateSwatch(_ preview: UIImageView) {
    UIImage.Pixel.configureCache(countLimit: 64)
    preview.image = UIImage.Pixel.makeImage(.label, traits: preview.traitCollection)
}
```

## Alerts and action sheets

`addCancel` adds a localized Cancel action, with an optional handler. On iPad, anchor an action sheet to its presenting control.

```swift
@MainActor
func confirmDeletion(from presenter: UIViewController, delete: @escaping @MainActor () -> Void) {
    let alert = UIAlertController(title: "Delete item?", message: "This removes it from the list.")
    alert.addAction(title: "Delete", style: .destructive) { _ in delete() }
    alert.addCancel()
    presenter.present(alert, animated: true)
}

#if os(iOS)
@MainActor
func showOptions(from presenter: UIViewController, button: UIButton) {
    let sheet = UIAlertController(title: "Options", style: .actionSheet)
    sheet.addAction(title: "Refresh", style: .default)
    sheet.addCancel()
    sheet.popoverPresentationController?.sourceView = button
    sheet.popoverPresentationController?.sourceRect = button.bounds
    presenter.present(sheet, animated: true)
}
#endif
```

## Window scenes and replacing the root

Set up `RootContainer` in the scene delegate and keep the returned window in your scene’s `window` property. The container embeds a child and animates replacement. Pass the window’s own scene when routing in a multiwindow app. `UIWindowScene.active` finds a foreground-active scene, and `keyWindow` looks up the key window in that scene.

```swift
@MainActor
func makeWindow(in scene: UIWindowScene, session: UISceneSession, home: UIViewController) -> UIWindow {
    let container = RootContainer(embedded: home)
    return container.makeKeyAndVisibleWindow(windowScene: scene, session: session)
}

@MainActor
func replaceRoot(in scene: UIWindowScene, with controller: UIViewController) throws {
    try RootContainer.set(root: controller, to: scene)
}
```

## Tab transitions

Create the controller with a transition delegate, then assign its view controllers. On iOS, swipe from a screen edge to move to an adjacent tab. The presets are `moveSlideTransition()` (the default), `coverSlideTransition()`, `removeSlideTransition()`, `parallaxTransition()`, and `slideFadeTransition()`. For custom directions and durations, create a pair of `TabBarSlideTransitioning` animators and pass them to `TabBarDelegate(slide:_:)`.

```swift
@MainActor
func makeTabs() -> TabBarController {
    let tabs = TabBarController(tabBarDelegate: .parallaxTransition())
    let home = UIViewController()
    home.tabBarItem = UITabBarItem(title: "Home", image: UIImage(systemName: "house"), tag: 0)
    let settings = UIViewController()
    settings.tabBarItem = UITabBarItem(title: "Settings", image: UIImage(systemName: "gear"), tag: 1)
    tabs.viewControllers = [home, settings]
    return tabs
}

@MainActor
func makeCustomTransition() -> TabBarDelegate {
    TabBarDelegate(
        slide: TabBarSlideTransitioning(.slideFadeFromLeft, duration: 0.25),
        TabBarSlideTransitioning(.slideFadeFromRight, duration: 0.25)
    )
}
```
