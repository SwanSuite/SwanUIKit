//
//  ImageResizingTests.swift
//  SwanUIKit
//
//  Created by Stanislav Pletnev.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import UIKit
import SwanUIKit

@MainActor
struct ImageResizingTests {
    @Test
    func resizingAtTheSamePointSizeCanChangeScaleAndOpacity() throws {
        let image = makeImage()

        let higherResolution = image.resized(image.size, scale: 2)
        #expect(higherResolution.scale == 2)
        #expect(higherResolution.cgImage?.width == 40)

        let opaque = try #require(image.resized(image.size, opaque: true).cgImage)
        #expect([CGImageAlphaInfo.none, .noneSkipFirst, .noneSkipLast].contains(opaque.alphaInfo))
    }

    @Test
    func scalingUsesTheRequestedFitOrFillMode() {
        let image = makeImage()
        let box = CGSize(width: 40, height: 40)

        #expect(image.scaled(to: box).size == CGSize(width: 40, height: 20))
        #expect(image.scaled(to: box, mode: .scaleAspectFill).size == CGSize(width: 80, height: 40))
        #expect(image.scaled(to: box, mode: .scaleToFill).size == box)
    }

    private func makeImage() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: CGSize(width: 20, height: 10), format: format).image { _ in }
    }
}
