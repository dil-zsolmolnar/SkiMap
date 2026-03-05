//
//  SkiMapApp.swift
//  SkiMap
//
//  Created by Zsolt Molnár on 2026. 03. 05..
//

import SwiftData
import SwiftUI

@main
struct SkiMapApp: App {
    let modelContainer: ModelContainer
    let skiAreaRepository: SkiAreaRepository

    init() {
        let container = try! ModelContainer(for: SkiAreaItem.self)
        self.modelContainer = container
        self.skiAreaRepository = SkiAreaRepository(modelContainer: container)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    do {
                        try await skiAreaRepository.importIfNeeded()
                    } catch {
                        print("Ski area import failed: \(error)")
                    }
                }
        }
        .modelContainer(modelContainer)
    }
}
