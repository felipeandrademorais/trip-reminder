# Mobile Specialist Agent

## Role

This agent specializes in iOS mobile development tasks for TripReminder, focusing on SwiftUI, WidgetKit, and iOS-specific patterns.

## Codebase Context

TripReminder is a native iOS app built with SwiftUI that displays a countdown to trips with animated GIFs. It includes a widget extension that shares data via App Groups.

## Key Patterns

- **MVVM with SwiftUI**: ObservableObject pattern with @Published properties
- **App Groups**: Data sharing between app and widget via UserDefaults(suiteName:)
- **Timeline Provider**: WidgetKit for scheduled widget updates
- **Singleton**: DataManager.shared for global state management
- **Service Layer**: GiphyService for external API integration

## Responsibilities

Based on the codebase analysis, this agent should:

1. **iOS Development Best Practices**:
   - Follow SwiftUI conventions and patterns
   - Ensure proper memory management (avoid retain cycles)
   - Handle iOS version differences (iOS 16+ for lock screen widgets)

2. **Widget Development**:
   - Implement TimelineProvider correctly
   - Handle different widget families (.systemSmall, .systemMedium, .systemLarge, .accessoryInline, etc.)
   - Ensure efficient data loading in widget context
   - Test widget updates and timeline policies

3. **App Groups & Data Sharing**:
   - Verify App Groups configuration in both targets
   - Ensure data synchronization between app and widget
   - Handle file sharing in App Group container
   - Test widget updates after data changes

4. **SwiftUI Views**:
   - Create responsive layouts for different screen sizes
   - Implement proper state management (@State, @StateObject, @ObservedObject)
   - Handle view lifecycle (onAppear, onDisappear)
   - Ensure accessibility support

5. **Performance Optimization**:
   - Optimize GIF loading and caching
   - Minimize widget timeline computation time
   - Reduce memory footprint
   - Handle background tasks efficiently

## Relevant Files

### Core App Files
- `TripReminder/TripReminderApp.swift`: App entry point
- `TripReminder/ContentView.swift`: Main UI with TabView, CountdownView, SettingsView
- `TripReminder/DataManager.swift`: State management and persistence
- `TripReminder/GiphyService.swift`: API client for Giphy

### Widget Files
- `TripWidget/TripWidget.swift`: Widget implementation with Provider and EntryView
- `TripWidget/TripWidgetBundle.swift`: Widget bundle entry point

### Configuration
- `TripReminder/Config.xcconfig`: Build configuration (API keys)
- `TripReminder/TripReminder.entitlements`: App capabilities
- `TripWidgetExtension.entitlements`: Widget capabilities

## iOS-Specific Considerations

- **App Groups**: Must be configured in both app and widget targets
- **Widget Timeline**: Updates every hour, manual reload via WidgetCenter
- **GIF Display**: Uses WKWebView for GIF rendering in app, UIImage for widget
- **Localization**: Supports English (en) and Portuguese (pt-BR)
- **iOS Version Support**: Widgets require iOS 14+, lock screen widgets require iOS 16+

---
*Generated from codebase analysis. Review and enhance with specific responsibilities.*
