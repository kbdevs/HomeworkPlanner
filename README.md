# HomeworkPlanner

Karsten Palmer - CIS 137 Final Project

HomeworkPlanner is an iPhone app that keeps track of homework for all of my classes in one place. The assignment due soonest is always at the top, overdue work turns red, and everything is saved with SwiftData.

<img src="HomeworkPlanner/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="HomeworkPlanner app icon" width="120">

## Features

- Add an assignment with its class, title, due date and time, and notes. The Add button stays off until the class and title are filled in.
- The list is sorted by due date, so the assignment due soonest is at the top.
- Each row shows the class, the title, and how many days are left. Overdue assignments are red.
- Tap the circle, swipe right, or long-press a row to mark an assignment done. Swipe left or long-press to delete it.
- The filter at the top switches between All, Open, and Done.
- A progress bar shows how many assignments are done, with open and overdue counts below it.
- Tap an assignment to open its detail screen and change the class, title, due date, or notes, or mark it done.
- The list is saved with SwiftData, so it is still there after the app is closed and opened again.
- The app icon is a notebook page with a check mark that I designed for this app.

## MVVM structure

- Model: `HomeworkPlanner/Assignment.swift` has the `Assignment` SwiftData model and the planner logic: the overdue check, days until the due date, the due label, sorting by due date, the filter, the open, done, and overdue counts, and the completion progress.
- View-model: `HomeworkPlanner/PlannerViewModel.swift` loads the assignments from SwiftData with a `FetchDescriptor`. It adds, completes, deletes, and saves assignments, and it keeps the selected filter.
- View: `HomeworkPlanner/ContentView.swift` has the list screen, the add form, and the detail screen. The views only call the view-model to change data.

`HomeworkPlannerApp.swift` creates the SwiftData container and gives its context to the view-model.

## Persistent storage

My proposal planned to save the list as a JSON file. After the proposal feedback, I switched to SwiftData, because a homework list changes all the time and SwiftData is built for data that is updated often.

## Running the app

Open `HomeworkPlanner.xcodeproj` in Xcode and run the HomeworkPlanner scheme on an iPhone simulator with iOS 18 or later.
