//
//  TabBarControllerTests.swift
//  SwanUIKit
//
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import UIKit
import SwanUIKit

@MainActor
struct TabBarControllerTests {
    @Test
    func defaultControllersUseDistinctTransitionDelegates() {
        let first = TabBarController()
        let second = TabBarController()
        let firstDelegate = first.delegate as? TabBarDelegate
        let secondDelegate = second.delegate as? TabBarDelegate

        #expect(firstDelegate != nil)
        #expect(secondDelegate != nil)
        #expect(firstDelegate !== secondDelegate)
    }
}
