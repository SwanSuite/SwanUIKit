# SwanUIKit

[![Swift 6](https://img.shields.io/badge/Swift-6-F49124.svg)](https://www.swift.org/)
[![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-compatible-52B1F4.svg)](https://www.swift.org/documentation/package-manager/)
[![Platforms](https://img.shields.io/badge/platforms-iOS_%7C_tvOS-52B1F4.svg)](#требования)
![Repository Size](https://img.shields.io/github/repo-size/SwanSuite/SwanUIKit?color=lightgray)
[![GitHub release](https://img.shields.io/github/v/release/SwanSuite/SwanUIKit?color=52B1F4)](https://github.com/SwanSuite/SwanUIKit/releases)

[![English](https://img.shields.io/badge/Language-English-EBAC73.svg)](README.md)

## Требования

Swift 6.0 или новее. Пакет зависит от SwanCore.

| Платформа | Минимальная версия |
| --- | ---: |
| iOS | 15 |
| tvOS | 15 |

## Установка

Добавьте зависимость и подключите библиотечный продукт `SwanUIKit` к таргету.

```swift
.package(url: "https://github.com/SwanSuite/SwanUIKit", from: "1.0.0")
```

## Возможности

Добавьте библиотеку `SwanUIKit` к своему таргету и подключите `import SwanUIKit`. Пакет предоставляет цепочки настройки представлений, вспомогательные методы Auto Layout, расширения для оформления и отступов, обработку изображений, алерты и контейнерные контроллеры. Для локальной сборки и тестов откройте `SwanSuite.xcworkspace` и выберите схему `SwanUIKit`.

`TabBarController` доступен на iOS и tvOS. Свайпы от края экрана и расширения `UISwitch` доступны только на iOS.

Чтобы включить переход с параллаксом между вкладками, используйте `TabBarController(tabBarDelegate: .parallaxTransition())`.
Для короткого сдвига с плавной сменой прозрачности передайте `.slideFadeTransition()`.

При переходе с SwanKit импортируйте `SwanDevice` для `ImagePicker` и `SwanCore` для `Bundle.UIKit`. Для изменения размера изображения используйте `resized(_:scale:opaque:)`.

## Документация

В руководстве есть примеры настройки view, оформления, отступов, теней, обработки изображений, алертов, сцен окна и переходов между вкладками. [Руководство на русском](Documentation/ru/Guide.md) · [English guide](Documentation/en/Guide.md)

## Демо

Откройте `Demo/SwanUIKitDemo.xcodeproj`, выберите схему `SwanUIKitDemo` и запустите приложение на iOS 17 или новее. Вкладка **Features** содержит экраны из SwanKit с отступами, адаптивными тенями, алертами и меню действий. Вкладка **Images** показывает масштабирование, изменение размера, заливку фона и образец цвета из `UIImage.Pixel`. Во вкладке **Controls** можно сменить тему, переключить индикатор активности и изменить прогресс. Выберите **Slide**, **Cover**, **Remove**, **Parallax** или **Slide & Fade**, затем нажмите на вкладку или проведите пальцем от края экрана, чтобы увидеть переход. На экране **Adaptive Shadows** выберите **Window**, **Light** или **Dark**, чтобы сравнить тень со смещением вниз в светлой теме и свечение без смещения в тёмной. Демо использует `shadow(resolving:)`, чтобы задать все параметры тени для каждой темы. Ползунки меняют расширение контура, радиус размытия, вертикальное смещение и непрозрачность. Рядом отображаются текущие значения. Настройки ползунков сохраняются отдельно для светлой и тёмной тем.

Запустите Product → Test на симуляторе iPhone, чтобы проверить ввод текста, жесты, действия алертов и изменение масштаба и фона изображения. Чтобы обновить проект Xcode после изменения его спецификации, выполните `xcodegen generate --spec SwanUIKit/Demo/project.yml` из корня workspace.
