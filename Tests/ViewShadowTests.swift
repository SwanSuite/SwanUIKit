//
//  ViewShadowTests.swift
//  SwanUIKit
//
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import UIKit
import SwanUIKit

@MainActor
struct ViewShadowTests {
    @Test
    func movingAViewBetweenParentsPreservesItsShadow() {
        guard #available(iOS 17.0, tvOS 17.0, *) else { return }

        let firstParent = UIView()
        let secondParent = UIView()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
            .shadow(radius: 8, opacity: 0.5)
        let shadowLayer = view.shadowLayer

        firstParent.addSubview(view)
        view.setNeedsLayout()
        view.layoutIfNeeded()
        #expect(shadowLayer.superlayer === firstParent.layer)

        view.removeFromSuperview()
        #expect(shadowLayer.superlayer == nil)

        secondParent.addSubview(view)
        view.setNeedsLayout()
        view.layoutIfNeeded()
        #expect(view.shadowLayer === shadowLayer)
        #expect(shadowLayer.superlayer === secondParent.layer)
        #expect(shadowLayer.shadowRadius == 8)
        #expect(shadowLayer.shadowOpacity == 0.5)
    }
}
