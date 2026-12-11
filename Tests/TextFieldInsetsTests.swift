//
//  TextFieldInsetsTests.swift
//  SwanUIKit
//
//  Created by Stanislav Pletnev.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import UIKit
import SwanUIKit

@MainActor
struct TextFieldInsetsTests {
    @Test
    func textAndEditingRectsApplyInsetsToUIKitLayout() {
        let field = UITextField()
        let bounds = CGRect(x: 0, y: 0, width: 200, height: 40)
        let textRect = field.textRect(forBounds: bounds)
        let editingRect = field.editingRect(forBounds: bounds)
        let insets = UIEdgeInsets(top: 2, left: 8, bottom: 3, right: 12)

        field.textRectInsets = insets

        #expect(field.textRect(forBounds: bounds) == textRect.inset(by: insets))
        #expect(field.editingRect(forBounds: bounds) == editingRect.inset(by: insets))
        #expect(UITextField().textRect(forBounds: bounds) == textRect)
    }
}
