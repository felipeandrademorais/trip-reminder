# Architecture

## Overview

TripReminder utiliza uma arquitetura MVVM simplificada com SwiftUI, dividida em dois targets principais: o app principal e a extensão de widget. A comunicação entre eles é feita via App Groups usando UserDefaults compartilhado.

## Key Patterns

### 1. Singleton Pattern
- `DataManager.shared`: Única instância gerenciando estado global da aplicação
- Garante consistência de dados entre views e widget

### 2. ObservableObject / Published Properties
- `DataManager` conforma a `ObservableObject`
- Propriedades `@Published` notificam mudanças automaticamente
- Views usam `@StateObject` ou `@ObservedObject` para reatividade

### 3. App Groups
- Compartilhamento de dados entre app e widget extension
- UserDefaults com `suiteName: "group.com.trip.reminder"`
- FileManager container para cache de GIFs

### 4. Timeline Provider (WidgetKit)
- `Provider` implementa `TimelineProvider`
- Atualizações agendadas a cada hora
- Suporte a múltiplos tamanhos de widget

### 5. Service Layer
- `GiphyService`: Cliente HTTP isolado para API externa
- Métodos assíncronos com completion handlers
- Tratamento de erros e fallbacks

## Project Structure

```
TripReminder/
├── TripReminder/                    # App Target
│   ├── TripReminderApp.swift        # Entry point
│   ├── ContentView.swift            # Main UI (TabView)
│   ├── DataManager.swift            # State & persistence
│   ├── GiphyService.swift           # API client
│   ├── GiphyModels.swift            # Data models
│   ├── Assets.xcassets/             # Images, colors
│   ├── Localizable.strings          # i18n (en, pt-BR)
│   └── Config.xcconfig              # Build config
│
├── TripWidget/                      # Widget Extension
│   ├── TripWidget.swift             # Widget implementation
│   ├── TripWidgetBundle.swift       # Widget bundle
│   ├── Assets.xcassets/             # Widget assets
│   └── Localizable.strings          # Widget i18n
│
└── TripReminder.xcodeproj/          # Xcode project
```

## Data Flow

1. **User Input** → `SettingsView` → `DataManager`
2. **DataManager** → UserDefaults (App Group) → Widget reload
3. **GIF Selection** → `GiphyService` → Download → Cache → `DataManager`
4. **Widget** → UserDefaults (App Group) → `Provider` → Timeline update

## Dependencies

- **SwiftUI**: Framework de UI
- **WidgetKit**: Widget extension framework
- **WebKit**: Exibição de GIFs via WKWebView
- **Combine**: Reactive programming (via SwiftUI)
- **Foundation**: Networking, FileManager, UserDefaults

---
*Generated from codebase analysis. Review and enhance with specific details.*
