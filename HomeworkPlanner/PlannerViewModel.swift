import Foundation
import Observation
import SwiftData

// VIEW-MODEL: keeps the list of assignments and makes every change to it
@MainActor
@Observable
final class PlannerViewModel {
    private let modelContext: ModelContext
    private(set) var assignments: [Assignment] = []
    var filter: AssignmentFilter = .all

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchAssignments()
    }

    // What the list shows: the chosen filter, due soonest first
    var visibleAssignments: [Assignment] {
        assignments.filtered(by: filter).sortedByDueDate()
    }

    var openCount: Int { assignments.openCount }
    var completedCount: Int { assignments.completedCount }
    var overdueCount: Int { assignments.overdueCount() }
    var completionProgress: Double { assignments.completionProgress }
    var totalCount: Int { assignments.count }

    // Load every saved assignment from SwiftData
    func fetchAssignments() {
        let descriptor = FetchDescriptor<Assignment>(sortBy: [SortDescriptor(\.dueDate)])
        assignments = (try? modelContext.fetch(descriptor)) ?? []
    }

    func addAssignment(className: String, title: String, dueDate: Date, notes: String) {
        let assignment = Assignment(
            className: className.trimmingCharacters(in: .whitespacesAndNewlines),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            dueDate: dueDate,
            notes: notes
        )
        modelContext.insert(assignment)
        save()
    }

    func toggleCompleted(_ assignment: Assignment) {
        assignment.isCompleted.toggle()
        save()
    }

    func delete(_ assignment: Assignment) {
        modelContext.delete(assignment)
        save()
    }

    // Save to disk, then reload so the list matches the store
    func save() {
        try? modelContext.save()
        fetchAssignments()
    }
}
