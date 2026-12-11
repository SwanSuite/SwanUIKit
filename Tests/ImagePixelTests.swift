//
//  ImagePixelTests.swift
//  SwanUIKit
//
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import UIKit
import SwanUIKit

@MainActor
struct ImagePixelTests {
    @Test
    func explicitTraitsResolveDynamicColorsIndependentlyOfCurrentTraits() throws {
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)
        let color = UIColor { $0.userInterfaceStyle == .dark ? .white : .black }
        let black = try #require(UIImage.Pixel.makeImage(.black).pngData())
        let white = try #require(UIImage.Pixel.makeImage(.white).pngData())

        light.performAsCurrent {
            #expect(UIImage.Pixel.makeImage(color, traits: light).pngData() == black)
            #expect(UIImage.Pixel.makeImage(color, traits: dark).pngData() == white)
        }
    }

    @Test
    func defaultTraitsFollowChangesInCurrentAppearance() throws {
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)
        let color = UIColor { $0.userInterfaceStyle == .dark ? .white : .black }
        let black = try #require(UIImage.Pixel.makeImage(.black).pngData())
        let white = try #require(UIImage.Pixel.makeImage(.white).pngData())

        light.performAsCurrent {
            #expect(UIImage.Pixel.makeImage(color).pngData() == black)
        }
        dark.performAsCurrent {
            #expect(UIImage.Pixel.makeImage(color).pngData() == white)
        }
    }
}
