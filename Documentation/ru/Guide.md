# Возможности SwanUIKit

Подключите продукт `SwanUIKit` к таргету SwiftPM. Примеры используют `UIKit` и `SwanUIKit`. Минимум библиотеки — iOS 15 и tvOS 15.

```swift
import UIKit
import SwanUIKit
```

## Настройка view и Auto Layout

Методы цепочек настраивают экземпляр и возвращают его для дальнейшей настройки. Вызовите `autolayout()` на типе, чтобы создать view, или на экземпляре, чтобы отключить преобразование autoresizing mask в constraints. Метод `activate()` активирует массив constraints.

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

## Медиа и элементы управления

Цепочки для image view настраивают изображения, подсветку и SF Symbols. Текущий прогресс и запуск индикатора задаются через UIKit. Цепочки для переключателя доступны на iOS.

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

## Оформление, отступы и углы

Настройте оформление до добавления представлений в окно. Прокси оформления поддерживает динамические свойства из примера. `contentInsets` влияет на отрисовку и измерение текста UILabel, а также может изменить внутренний размер view. Для размещения дочерних view используйте layout margins или constraints. `textRectInsets` меняет области показа и редактирования текста. `UIRoundedView` маскирует выбранные углы.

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

## Цвета и адаптивные тени

Цвет можно создать из шестнадцатеричного RGB или 8-битных каналов. `UIColor.random` генерирует случайный RGB, а `isDark` даёт приблизительную оценку яркости. Тени доступны с iOS 17 и tvOS 17. Передайте фиксированные параметры в `shadow(...)` или `shadow(_:)`, либо используйте `shadow(resolving:)`, чтобы пересчитать параметры при смене темы. `spread` расширяет контур перед размытием. Слой тени расположен рядом со слоем view, поэтому обрезку содержимого можно включить. Родительская view всё ещё может обрезать тень.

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

## Масштабирование, фон и кэш изображений

Размеры изображений задаются в пунктах. `resized` отрисовывает изображение в точном размере и берёт масштаб исходника при `scale: 0`. `scaled` сохраняет пропорции для fit и fill. При fill результат может превышать целевой размер по одной оси. `withSolidBackground` центрирует изображение на непрозрачном холсте. `UIImage.Pixel` возвращает кэшируемый одноцветный образец размером один пункт на сторону. Для динамических цветов передавайте traits целевой view и запрашивайте изображение повторно при их изменении. `UIImage.cost` возвращает оценку размера в байтах для кэшей SwanCore.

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

## Алерты и меню действий

`addCancel` добавляет локализованное действие Cancel с необязательным обработчиком. На iPad привяжите меню действий к элементу, который его открывает.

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

## Сцены окна и замена корневого контроллера

Создайте `RootContainer` в делегате сцены и сохраните возвращённое окно в свойстве `window`. Контейнер встраивает дочерний контроллер и анимирует его замену. В приложении с несколькими окнами передавайте сцену конкретного окна. `UIWindowScene.active` находит активную сцену, а `keyWindow` возвращает её ключевое окно.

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

## Переходы между вкладками

Создайте контроллер с делегатом переходов и назначьте контроллеры вкладок. На iOS свайп от края открывает соседнюю вкладку. Доступны `moveSlideTransition()` (по умолчанию), `coverSlideTransition()`, `removeSlideTransition()`, `parallaxTransition()` и `slideFadeTransition()`. Для собственных направлений и длительности создайте два `TabBarSlideTransitioning` и передайте их в `TabBarDelegate(slide:_:)`.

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
