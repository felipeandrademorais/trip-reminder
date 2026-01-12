# AGENTS.md

## Dev environment tips
- Use Xcode 15+ for development (required for SwiftUI and WidgetKit features).
- Build the project with ⌘B (Product → Build) before running.
- Run the app with ⌘R (Product → Run) or select the scheme and press Run.
- Use SwiftUI Previews (⌘⌥P) for rapid UI iteration without running the full app.
- Store generated artefacts in `.context/` so reruns stay deterministic.
- Ensure App Groups are configured in both `TripReminder` and `TripWidgetExtension` targets before testing widget functionality.

## Testing instructions
- Execute tests with ⌘U (Product → Test) or use the Test Navigator (⌘6).
- Use test schemes to run specific test suites or individual tests.
- Enable code coverage in Xcode (Product → Scheme → Edit Scheme → Test → Options → Code Coverage).
- Test widgets by running the `TripWidgetExtension` scheme and using the Widget Gallery in the Simulator.
- Add or update tests alongside any feature or bug fix changes.
- Use XCTest framework for unit and integration tests.

## PR instructions
- Follow Conventional Commits (for example, `feat(widget): add lock screen widget support`).
- Cross-link new scaffolds in `.context/docs/README.md` and `.context/agents/README.md` so future agents can find them.
- Include screenshots or screen recordings when UI behavior changes.
- Verify that both app and widget targets build successfully before opening a PR.
- Test widget updates by adding widgets to the Simulator's home screen and lock screen.
- Ensure App Groups configuration is documented if changed.

## Repository map
- `README.md` — Project overview, features, and setup instructions. Update when adding major features or changing setup requirements.
- `TripReminder/` — Main app target containing SwiftUI views, data management, and services. Core app logic lives here.
  - `TripReminderApp.swift` — App entry point, edit only for app-level configuration.
  - `ContentView.swift` — Main UI views (CountdownView, SettingsView), edit for UI changes.
  - `DataManager.swift` — State management and persistence, edit for data model changes.
  - `GiphyService.swift` — Giphy API client, edit for API integration changes.
- `TripReminder.xcodeproj/` — Xcode project file. Edit only when adding/removing files, targets, or build settings.
- `TripReminderIcon.icon/` — App icon assets. Edit when updating app icon.
- `TripWidget/` — Widget extension target. Contains widget implementation and timeline provider.
  - `TripWidget.swift` — Widget views and provider, edit for widget UI/logic changes.
  - `TripWidgetBundle.swift` — Widget bundle entry point, rarely needs editing.
- `TripWidgetExtension.entitlements` — Widget capabilities (App Groups). Edit when changing App Group configuration.

## SwiftUI Development Guidelines
- Use `@StateObject` for view-owned ObservableObjects (like DataManager).
- Use `@ObservedObject` when passing ObservableObjects between views.
- Prefer `@State` for simple local view state.
- Use `@Published` properties in ObservableObject classes to trigger view updates.
- Leverage SwiftUI Previews for rapid iteration (⌘⌥P to refresh).
- Test different widget families using Preview macros (`#Preview(as: .systemSmall)`).

## Widget Development Guidelines
- Widget timeline updates every hour automatically.
- Call `WidgetCenter.shared.reloadAllTimelines()` after data changes in the app.
- Test widgets in the Simulator using Widget Gallery (long press home screen → "+").
- Ensure App Group is configured in both app and widget targets.
- Keep widget timeline computation lightweight (avoid heavy operations in `getTimeline`).
- Support multiple widget families: `.systemSmall`, `.systemMedium`, `.systemLarge`, `.accessoryInline`, `.accessoryCircular`, `.accessoryRectangular`.

## Common Tasks
- **Adding a new view**: Create SwiftUI view in `TripReminder/`, add to navigation if needed.
- **Modifying data model**: Update `DataManager.swift` and ensure UserDefaults keys are consistent.
- **Changing widget appearance**: Edit `TripWidgetEntryView` in `TripWidget/TripWidget.swift`.
- **Updating API integration**: Modify `GiphyService.swift` and test with real API key.
- **Adding localization**: Update `Localizable.strings` files in both `TripReminder/` and `TripWidget/`.

## AI Context References
- Documentation index: `.context/docs/README.md`
- Agent playbooks: `.context/agents/README.md`
- Architecture guide: `.context/docs/architecture.md`
- Data flow documentation: `.context/docs/data-flow.md`
- Contributor guide: `CONTRIBUTING.md` (if exists)
