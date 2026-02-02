//
//  ComponentArchitectureApp.swift
//  ComponentArchitecture
//
//  Created by Gustavo Nascimento on 30/01/2026.
//

import SwiftUI

@main
struct ComponentArchitectureApp: App {
    var body: some Scene {
        WindowGroup {
            ComponentListView(model: .init())
        }
    }
}
