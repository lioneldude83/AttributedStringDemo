//
//  AttributedStringDemoApp.swift
//  AttributedStringDemo
//
//  Created by Lionel Ng on 4/11/25.
//

import SwiftUI
import SwiftData

@main
struct AttributedStringDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Note.self)
    }
}
