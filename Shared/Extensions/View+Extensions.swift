//
//  File.swift
//  Fever2
//
//  Created by Jose Luis Escolá García on 9/12/25.
//

import SwiftUI

// MARK: - Keyboard dismissal helper

public extension View {
    func hideKeyboardOnTap() -> some View {
        self.simultaneousGesture(
            TapGesture().onEnded {
                #if canImport(UIKit)
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil,
                    from: nil,
                    for: nil
                )
                #endif
            }
        )
    }
}
