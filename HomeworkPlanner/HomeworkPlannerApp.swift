import SwiftData
import SwiftUI

@main
struct HomeworkPlannerApp: App {
    // One SwiftData container keeps the assignments saved between launches
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: Assignment.self)
        } catch {
            fatalError("Could not set up SwiftData: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(modelContext: container.mainContext)
        }
        .modelContainer(container)
    }
}
