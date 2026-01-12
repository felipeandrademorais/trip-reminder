# Project Overview

## Summary

TripReminder é um aplicativo iOS nativo desenvolvido em SwiftUI que permite aos usuários acompanhar a contagem regressiva para suas próximas viagens. O app oferece uma experiência visual rica com GIFs animados do Giphy relacionados ao destino e inclui suporte completo a Widgets para a tela de início e widgets da tela de bloqueio (iOS 16+).

## Architecture

O projeto segue uma arquitetura MVVM simplificada com SwiftUI:

- **View Layer**: SwiftUI views (`ContentView.swift`, `TripWidget.swift`)
- **Data Layer**: `DataManager` (singleton) gerencia estado e persistência via UserDefaults compartilhado
- **Service Layer**: `GiphyService` para integração com API externa
- **Widget Extension**: Target separado que compartilha dados via App Groups

### Padrões Arquiteturais

1. **Singleton Pattern**: `DataManager.shared` para estado global
2. **ObservableObject**: Uso de `@Published` e `@StateObject` para reatividade
3. **App Groups**: Compartilhamento de dados entre app e widget via `UserDefaults(suiteName:)`
4. **Timeline Provider**: WidgetKit para atualizações agendadas do widget

## Key Components

### 1. TripReminder (App Target)

- **`TripReminderApp.swift`**: Ponto de entrada da aplicação, configura o tema com `BrandOrange`
- **`ContentView.swift`**: View principal com TabView contendo:
  - `CountdownView`: Exibe contagem regressiva com GIF de fundo
  - `SettingsView`: Formulário para configurar destino, data e selecionar GIF
  - `GifSelectionView`: Interface de busca e seleção de GIFs
- **`DataManager.swift`**: 
  - Gerencia persistência via UserDefaults compartilhado
  - Calcula dias restantes
  - Gerencia cache de GIFs no App Group container
  - Atualização automática diária de GIFs (opcional)
- **`GiphyService.swift`**: 
  - Cliente HTTP para API do Giphy
  - Suporte a localização (`lang` parameter)
  - Paginação e busca

### 2. TripWidgetExtension (Widget Target)

- **`TripWidget.swift`**: 
  - `Provider`: Timeline provider que atualiza a cada hora
  - `TripWidgetEntryView`: Views adaptativas para diferentes tamanhos de widget
  - Suporte para `.systemSmall`, `.systemMedium`, `.systemLarge` e widgets de bloqueio (iOS 16+)
- **`TripWidgetBundle.swift`**: Bundle do widget

### 3. Recursos Compartilhados

- **App Group**: `group.com.trip.reminder` para compartilhamento de dados
- **Localização**: Suporte para Inglês (en) e Português (pt-BR)
- **Assets**: Cores personalizadas (`BrandOrange`) e ícones

---
*Generated from codebase analysis. Review and enhance with specific details.*
