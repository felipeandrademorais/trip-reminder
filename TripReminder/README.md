# TripReminder

## Overview
TripReminder is a SwiftUI iOS application designed to help users count down the days to their upcoming trips. It features a dynamic background that displays GIFs related to the destination, which can be updated daily. The app also integrates with a Home Screen Widget to keep the countdown visible at a glance.

## Architecture
The application follows the **MVVM (Model-View-ViewModel)** architectural pattern:

- **Model**: `GiphyModels.swift` defines the data structures for the GIPHY API responses.
- **ViewModel / State Manager**: `DataManager.swift` acts as the central source of truth. It conforms to `ObservableObject` and manages:
  - App state (Destination, Trip Date, GIF URL).
  - Persistence using `UserDefaults` (shared via App Groups).
  - Business logic for GIF fetching and daily updates.
- **View**: `ContentView.swift` handles the UI rendering, observing changes from `DataManager`.

## Folder Structure & Implementation Details

### `/TripReminder`

#### `TripReminderApp.swift`
- **Purpose**: The application entry point.
- **Role**: Initializes the `ContentView` and sets up the main window group.

#### `ContentView.swift`
- **Purpose**: The primary user interface.
- **Key Responsibilities**:
  - Displays the countdown timer (days remaining).
  - Shows the destination name and current background GIF.
  - Provides a Settings sheet (`SettingsView`) for user configuration:
    - Set Destination and Date.
    - Toggle automatic GIF updates.
    - Search and select specific GIFs manually.
- **Technical Decisions**:
  - Uses `ZStack` to layer the countdown over the background GIF.
  - Implements `GifWebView` (UIViewRepresentable) to render animated GIFs.
  - Observes `DataManager` for reactive UI updates.

#### `DataManager.swift`
- **Purpose**: Centralized data management and business logic.
- **Key Responsibilities**:
  - **Persistence**: Uses `UserDefaults` with a specific `suiteName` (App Group) to share data with the Widget.
  - **GIF Logic**: Handles fetching GIFs from GIPHY API, caching them locally, and managing the "Daily Update" logic.
  - **State Publishing**: Exposes `@Published` properties for SwiftUI views to observe.
- **Key Functions**:
  - `checkForDailyGifUpdate()`: Checks if the GIF has been updated today; if not, fetches a new one.
  - `daysRemaining()`: Calculates the number of days between now and the trip date.

#### `GiphyService.swift`
- **Purpose**: Networking layer for GIPHY API interaction.
- **Key Responsibilities**:
  - Fetches trending or search-based GIFs.
  - Handles API authentication (API Key from `Info.plist`).
  - Parses JSON responses into `GifCandidate` objects.

#### `GiphyModels.swift`
- **Purpose**: Data models for API mapping.
- **Contents**: `GiphyResponse`, `GiphyImage`, `GifCandidate`.
- **Protocol Compliance**: `Codable`, `Identifiable`, `Sendable`.

## Setup & Configuration
- **App Groups**: The app relies on an App Group (e.g., `group.com.trip.reminder`) to share data between the main app and the widget. This must be configured in the "Signing & Capabilities" tab in Xcode.
- **GIPHY API Key**: The API key is retrieved from `Info.plist` (Key: `GiphyApiKey`). Ensure this key is present for network requests to succeed.

## Improvement Suggestions

1. **Error Handling**:
   - Improve network error handling in `GiphyService` to propagate errors to the UI (currently prints to console).
   - Add UI feedback for network failures (e.g., toasts or alerts).

2. **Code Sharing**:
   - Extract common logic (like "Days Remaining" calculation) into a shared Swift Package or Framework to be used by both the App and the Widget, reducing code duplication.

3. **Dependency Injection**:
   - Inject `GiphyService` into `DataManager` rather than instantiating it directly, to facilitate unit testing.

4. **Hardcoded Strings**:
   - Move the App Group Identifier (`group.com.trip.reminder`) and UserDefaults keys to a dedicated `Constants` file to avoid typos and simplify updates.

5. **Concurrency**:
   - Refactor `GiphyService` to use Swift's modern `async/await` pattern instead of completion handlers for cleaner, more readable code.
