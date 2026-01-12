# TripWidget

## Overview
TripWidget is a WidgetKit extension for the TripReminder app. It displays the countdown to the user's trip directly on the iOS Home Screen and on the Lock Screen (iOS 16+). It supports Small, Medium, and Large widget families on the Home Screen and accessory widget families on the Lock Screen, updating periodically to show the correct days remaining and the current background GIF where applicable.

## Architecture
The widget uses the **WidgetKit** framework, adhering to the `TimelineProvider` protocol to drive updates.

- **Provider**: Generates the timeline of entries.
- **Entry**: Holds the data for a specific point in time.
- **View**: Renders the widget UI based on the entry data.

## Folder Structure & Implementation Details

### `/TripWidget`

#### `TripWidgetBundle.swift`
- **Purpose**: The entry point for the widget extension.
- **Role**: Groups the widget definition (`TripWidget`).

#### `TripWidget.swift`
- **Purpose**: Contains the core logic and UI for the widget.
- **Components**:
  - **`Provider` (TimelineProvider)**:
    - Responsible for fetching data and creating timeline entries.
    - **Data Source**: Reads from the shared `UserDefaults` (App Group) and shared file container.
    - **Timeline Policy**: Updates every hour (`.after(nextUpdateDate)`).
  - **`TripEntry` (TimelineEntry)**:
    - Represents the state of the widget at a given time.
    - Properties: `date`, `data` (WidgetData).
  - **`TripWidgetEntryView` (View)**:
    - The SwiftUI view that renders the widget.
    - Adapts layout based on `widgetFamily`:
      - Home Screen: `.systemSmall`, `.systemMedium`, `.systemLarge` (texto + fundo com GIF).
      - Lock Screen: `.accessoryInline`, `.accessoryCircular`, `.accessoryRectangular` (layout simplificado, sem GIF).
  - **`TripWidget` (Widget)**:
    - Configuration wrapper.
    - Sets supported families and display name.

## Data Sharing Mechanism
The Widget shares data with the main App via **App Groups**:
1. **UserDefaults**:
   - `tripDestination` (String)
   - `tripDate` (Double/Timestamp)
   - `tripGifURL` (String)
   - `isAutoGifUpdateEnabled` (Bool)
2. **File System**:
   - `cached_trip_gif.gif`: The main app downloads and saves the GIF data to the shared App Group container. The Widget reads this file directly to display the image, ensuring it works even when offline.

## Improvement Suggestions

1. **Code Duplication**:
   - The "Days Remaining" calculation logic is currently duplicated in both the App (`DataManager.swift`) and the Widget (`Provider.loadData()`).
   - **Recommendation**: Move this logic to a shared file (Target Membership for both) or a shared Framework.

2. **Image Caching**:
   - Currently, if the local file is missing, the widget attempts to download the image synchronously in `loadData()`.
   - **Recommendation**: While acceptable for widgets, optimizing this to use a dedicated image cache or ensuring the main app always keeps the file updated would improve performance.

3. **Shared Constants**:
   - The App Group Identifier (`group.com.trip.reminder`) is hardcoded. It should be moved to a shared `Constants.swift` file included in both targets.

4. **SwiftUI Previews**:
   - Expand the `#Preview` scenarios to cover more edge cases (e.g., very long destination names, 0 days remaining).
