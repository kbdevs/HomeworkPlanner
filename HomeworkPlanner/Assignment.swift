import Foundation
import SwiftData

// MODEL: one homework assignment saved with SwiftData
@Model
final class Assignment {
    // Called course, not className: SwiftData's stored object already has a
    // className property, and it showed "NSManagedObject" instead of the class
    var course: String = ""
    var title: String = ""
    var dueDate: Date = Date.now
    var notes: String = ""
    var isCompleted: Bool = false

    init(course: String, title: String, dueDate: Date, notes: String = "", isCompleted: Bool = false) {
        self.course = course
        self.title = title
        self.dueDate = dueDate
        self.notes = notes
        self.isCompleted = isCompleted
    }

    // Overdue means the due date has passed and the work is not finished
    func isOverdue(now: Date = .now) -> Bool {
        isCompleted == false && dueDate < now
    }

    // Whole days from today to the due date, negative when it is late
    func daysUntilDue(now: Date = .now, calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: now)
        let dueDay = calendar.startOfDay(for: dueDate)
        return calendar.dateComponents([.day], from: today, to: dueDay).day ?? 0
    }

    // Short status text for the list, like "Due in 3 days" or "2 days late"
    func dueLabel(now: Date = .now) -> String {
        if isCompleted {
            return "Done"
        }

        let days = daysUntilDue(now: now)

        if isOverdue(now: now) {
            if days >= 0 {
                return "Late today"
            }
            return days == -1 ? "1 day late" : "\(-days) days late"
        }

        switch days {
        case 0:
            return "Due today"
        case 1:
            return "Due tomorrow"
        default:
            return "Due in \(days) days"
        }
    }
}

// The three choices in the filter at the top of the list
enum AssignmentFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case open = "Open"
    case completed = "Done"

    var id: Self { self }

    func includes(_ assignment: Assignment) -> Bool {
        switch self {
        case .all:
            true
        case .open:
            assignment.isCompleted == false
        case .completed:
            assignment.isCompleted
        }
    }
}

// Planner logic that works on the whole list of assignments
extension Array where Element == Assignment {
    // Soonest due date first, then by title so the order never jumps around
    func sortedByDueDate() -> [Assignment] {
        sorted {
            if $0.dueDate == $1.dueDate {
                return $0.title.localizedStandardCompare($1.title) == .orderedAscending
            }
            return $0.dueDate < $1.dueDate
        }
    }

    func filtered(by filter: AssignmentFilter) -> [Assignment] {
        self.filter { filter.includes($0) }
    }

    var openCount: Int {
        self.filter { $0.isCompleted == false }.count
    }

    var completedCount: Int {
        count - openCount
    }

    func overdueCount(now: Date = .now) -> Int {
        self.filter { $0.isOverdue(now: now) }.count
    }

    // Finished share of all assignments, from 0 to 1
    var completionProgress: Double {
        isEmpty ? 0 : Double(completedCount) / Double(count)
    }
}
