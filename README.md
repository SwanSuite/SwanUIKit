# SwanUIKit

[![Swift 6](https://img.shields.io/badge/Swift-6-F49124.svg)](https://www.swift.org/)
[![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-compatible-52B1F4.svg)](https://www.swift.org/documentation/package-manager/)
[![Platforms](https://img.shields.io/badge/platforms-iOS_%7C_tvOS-52B1F4.svg)](#requirements)
![Repository Size](https://img.shields.io/github/repo-size/SwanSuite/SwanUIKit?color=lightgray)
[![GitHub release](https://img.shields.io/github/v/release/SwanSuite/SwanUIKit?color=52B1F4)](https://github.com/SwanSuite/SwanUIKit/releases)

[![Русский](https://img.shields.io/badge/Language-%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-52B1F4.svg)](README.ru.md)

## Requirements

Swift 6.0 or later. The package depends on SwanCore.

| Platform | Minimum version |
| --- | ---: |
| iOS | 15 |
| tvOS | 15 |

## Installation

Add the package dependency and select the `SwanUIKit` library product for your target.

```swift
.package(url: "https://github.com/SwanSuite/SwanUIKit", from: "1.0.0")
```

## Features

Add the `SwanUIKit` library product to your target and use `import SwanUIKit` to access fluent view configuration, Auto Layout helpers, appearance and inset extensions, image rendering, alerts, and container controllers. Open `SwanSuite.xcworkspace` and select the `SwanUIKit` scheme to build or test the local package.

`TabBarController` is available on iOS and tvOS. Swipe gestures from the screen edges and the `UISwitch` helpers are available only on iOS.

Use `TabBarController(tabBarDelegate: .parallaxTransition())` to opt in to a parallax transition between tabs.
Use `.slideFadeTransition()` for a short slide with a crossfade.

When migrating from SwanKit, import `SwanDevice` for `ImagePicker` and `SwanCore` for `Bundle.UIKit`. Use `resized(_:scale:opaque:)` to render an image at a new size.

## Documentation

The feature guide includes examples for view configuration, appearance, insets, shadows, image processing, alerts, window scenes, and tab transitions. [English guide](Documentation/en/Guide.md) · [Русская версия](Documentation/ru/Guide.md)

## Demo

Open `Demo/SwanUIKitDemo.xcodeproj`, select `SwanUIKitDemo`, and run it on iOS 17 or later. **Features** contains the original SwanKit demos for padding, adaptive shadows, alerts, and action sheets. **Images** demonstrates image scaling, resizing, solid backgrounds, and color swatches from `UIImage.Pixel`. **Controls** lets you change appearance, toggle an activity indicator, and advance a progress bar. Choose **Slide**, **Cover**, **Remove**, **Parallax**, or **Slide & Fade**, then tap a tab or swipe in from either screen edge to try the transition. On **Adaptive Shadows**, switch between **Window**, **Light**, and **Dark** to compare a downward shadow in light mode with a centered glow in dark mode. The demo uses `shadow(resolving:)` to configure the entire shadow for each style. The sliders adjust spread, blur radius, vertical offset, and opacity and show the current values. Slider adjustments are kept separately for light and dark appearances.

Use Product → Test on an iPhone simulator to run the UI tests. They cover text entry, edge swipes, alert actions, and changing image scaling and background. To regenerate the project after editing its spec, run `xcodegen generate --spec SwanUIKit/Demo/project.yml` from the workspace root.
