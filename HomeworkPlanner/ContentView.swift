import SwiftData
import SwiftUI

// VIEW: the list screen, the add form, and the detail screen
struct ContentView: View {
    @State private var viewModel: PlannerViewModel
    @State private var showingAddForm = false

    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: PlannerViewModel(modelContext: modelContext))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    SummaryHeader(viewModel: viewModel)
                }

                Section {
                    Picker("Show", selection: $viewModel.filter) {
                        ForEach(AssignmentFilter.allCases) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                Section {
                    if viewModel.visibleAssignments.isEmpty {
                        ContentUnavailableView(
                            emptyTitle,
                            systemImage: "checklist",
                            description: Text(emptyMessage)
                        )
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(viewModel.visibleAssignments) { assignment in
                            NavigationLink(value: assignment) {
                                AssignmentRow(assignment: assignment) {
                                    withAnimation { viewModel.toggleCompleted(assignment) }
                                }
                            }
                            // Swipe right to finish, swipe left to delete
                            .swipeActions(edge: .leading) {
                                Button {
                                    withAnimation { viewModel.toggleCompleted(assignment) }
                                } label: {
                                    Label(assignment.isCompleted ? "Not Done" : "Done",
                                          systemImage: assignment.isCompleted ? "arrow.uturn.backward" : "checkmark")
                                }
                                .tint(.green)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    withAnimation { viewModel.delete(assignment) }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            // Long press shows the same actions in a menu
                            .contextMenu {
                                Button {
                                    withAnimation { viewModel.toggleCompleted(assignment) }
                                } label: {
                                    Label(assignment.isCompleted ? "Mark as Not Done" : "Mark as Done",
                                          systemImage: assignment.isCompleted ? "arrow.uturn.backward.circle" : "checkmark.circle")
                                }

                                Button(role: .destructive) {
                                    withAnimation { viewModel.delete(assignment) }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Homework")
            .navigationDestination(for: Assignment.self) { assignment in
                AssignmentDetailView(assignment: assignment, viewModel: viewModel)
            }
            .toolbar {
                Button("Add Assignment", systemImage: "plus") {
                    showingAddForm = true
                }
            }
            .sheet(isPresented: $showingAddForm) {
                AddAssignmentView(viewModel: viewModel)
            }
        }
    }

    private var emptyTitle: String {
        switch viewModel.filter {
        case .all: "No Assignments"
        case .open: "Nothing Open"
        case .completed: "Nothing Done Yet"
        }
    }

    private var emptyMessage: String {
        switch viewModel.filter {
        case .all: "Tap + to add your first assignment."
        case .open: "Every assignment is finished."
        case .completed: "Check off an assignment to see it here."
        }
    }
}

// Progress bar and counts at the top of the list
struct SummaryHeader: View {
    let viewModel: PlannerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(viewModel.completedCount) of \(viewModel.totalCount) done")
                    .font(.headline)
                Spacer()
                Text("\(Int(viewModel.completionProgress * 100))%")
                    .font(.headline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            ProgressView(value: viewModel.completionProgress)

            HStack(spacing: 16) {
                Label("\(viewModel.openCount) open", systemImage: "circle")
                    .foregroundStyle(.secondary)
                Label("\(viewModel.overdueCount) overdue", systemImage: "exclamationmark.circle")
                    .foregroundStyle(viewModel.overdueCount > 0 ? Color.red : Color.secondary)
            }
            .font(.subheadline)
        }
        .padding(.vertical, 4)
    }
}

// One row in the list
struct AssignmentRow: View {
    let assignment: Assignment
    let toggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: toggle) {
                Image(systemName: assignment.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(assignment.isCompleted ? Color.green : Color.secondary)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(assignment.isCompleted ? "Mark as not done" : "Mark as done")

            VStack(alignment: .leading, spacing: 2) {
                Text(assignment.className)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tint)

                Text(assignment.title)
                    .font(.headline)
                    .strikethrough(assignment.isCompleted)
                    .foregroundStyle(assignment.isCompleted ? Color.secondary : Color.primary)

                // Overdue work is shown in red
                Text("\(assignment.dueLabel()) · \(assignment.dueDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(assignment.isOverdue() ? Color.red : Color.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

// Sheet for a new assignment
struct AddAssignmentView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: PlannerViewModel

    @State private var className = ""
    @State private var title = ""
    @State private var dueDate = AddAssignmentView.defaultDueDate()
    @State private var notes = ""

    // The Add button stays off until the class and title are filled in
    private var canSave: Bool {
        className.trimmingCharacters(in: .whitespaces).isEmpty == false
            && title.trimmingCharacters(in: .whitespaces).isEmpty == false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Assignment") {
                    TextField("Class", text: $className)
                        .textInputAutocapitalization(.words)
                    TextField("Title", text: $title)
                    DatePicker("Due", selection: $dueDate)
                }

                Section("Notes") {
                    TextField("Optional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Assignment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        viewModel.addAssignment(className: className, title: title, dueDate: dueDate, notes: notes)
                        dismiss()
                    }
                    .disabled(canSave == false)
                }
            }
        }
    }

    // New assignments start due tomorrow at 11:59 PM
    static func defaultDueDate() -> Date {
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: .now) ?? .now
        return calendar.date(bySettingHour: 23, minute: 59, second: 0, of: tomorrow) ?? tomorrow
    }
}

// Detail screen where an assignment can be edited or checked off
struct AssignmentDetailView: View {
    @Bindable var assignment: Assignment
    let viewModel: PlannerViewModel

    var body: some View {
        Form {
            Section {
                Label(assignment.dueLabel(), systemImage: statusIcon)
                    .foregroundStyle(statusColor)

                Button(assignment.isCompleted ? "Mark as Not Done" : "Mark as Done") {
                    withAnimation { viewModel.toggleCompleted(assignment) }
                }
            }

            Section("Details") {
                TextField("Class", text: $assignment.className)
                TextField("Title", text: $assignment.title)
                DatePicker("Due", selection: $assignment.dueDate)
            }

            Section("Notes") {
                TextField("Notes", text: $assignment.notes, axis: .vertical)
                    .lineLimit(3...8)
            }
        }
        .navigationTitle(assignment.title.isEmpty ? "Assignment" : assignment.title)
        .navigationBarTitleDisplayMode(.inline)
        // Edits save when the user goes back to the list
        .onDisappear { viewModel.save() }
    }

    private var statusIcon: String {
        if assignment.isCompleted { return "checkmark.circle.fill" }
        return assignment.isOverdue() ? "exclamationmark.circle.fill" : "clock"
    }

    private var statusColor: Color {
        if assignment.isCompleted { return .green }
        return assignment.isOverdue() ? .red : .primary
    }
}

#Preview {
    do {
        let container = try ModelContainer(
            for: Assignment.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext
        let calendar = Calendar.current
        context.insert(Assignment(className: "CIS 137", title: "Final Project",
                                  dueDate: calendar.date(byAdding: .day, value: 6, to: .now) ?? .now))
        context.insert(Assignment(className: "Psychology", title: "Module 17 Quiz",
                                  dueDate: calendar.date(byAdding: .day, value: -1, to: .now) ?? .now))
        context.insert(Assignment(className: "CIS 284", title: "Week 17 Assignment",
                                  dueDate: calendar.date(byAdding: .day, value: 2, to: .now) ?? .now,
                                  isCompleted: true))

        return ContentView(modelContext: context)
            .modelContainer(container)
    } catch {
        return Text("Failed to create preview: \(error.localizedDescription)")
    }
}
