---
status: unfilled
generated: 2026-01-15
---

# Data Flow & Integrations

Explain how data enters, moves through, and exits the system, including interactions with external services.

## Module Dependencies

- **TripReminder** (App) → **TripWidgetExtension** (Widget)
  - Compartilhamento via App Groups (`group.com.trip.reminder`)
  - UserDefaults compartilhado para dados de configuração
  - FileManager container compartilhado para cache de GIFs

## Service Layer

- **GiphyService**: Cliente HTTP para API do Giphy
  - Método: `fetchGifs(for:offset:limit:completion:)`
  - Autenticação: API Key via `Config.xcconfig` → `GiphyApiKey`
  - Formato: JSON (GiphyResponse → GifCandidate)

## High-level Flow

```
User Input (SettingsView)
    ↓
DataManager (save destination, date, GIF)
    ↓
UserDefaults (App Group) + FileManager (GIF cache)
    ↓
WidgetCenter.reloadAllTimelines()
    ↓
Widget Provider (reads from App Group)
    ↓
Widget UI Update
```

### Fluxo de Busca de GIF:

```
User types destination
    ↓
GiphyService.fetchGifs(query: destination)
    ↓
URLSession → Giphy API
    ↓
JSON Decode → [GifCandidate]
    ↓
User selects GIF
    ↓
DataManager.selectGif(url:)
    ↓
Download GIF → Save to App Group container
    ↓
Update UserDefaults → Widget reload
```

## Internal Movement

### App ↔ Widget Communication

1. **App → Widget**: 
   - `DataManager` salva em `UserDefaults(suiteName: "group.com.trip.reminder")`
   - Chama `WidgetCenter.shared.reloadAllTimelines()` após mudanças
   - Salva GIF em `FileManager.containerURL(forSecurityApplicationGroupIdentifier:)`

2. **Widget → App**:
   - `Provider.loadData()` lê do mesmo UserDefaults
   - Carrega GIF do cache compartilhado ou faz download se necessário

### Data Synchronization

- **Shared Keys**:
  - `tripDestination`: String
  - `tripDate`: Double (timestamp)
  - `tripGifURL`: String?
  - `isAutoGifUpdateEnabled`: Bool
  - `gifSearchTerm`: String
  - `lastGifFetchDate`: Double (timestamp)

- **Shared File**: `cached_trip_gif.gif` no App Group container

## External Integrations

### Giphy API

- **Endpoint**: `https://api.giphy.com/v1/gifs/search`
- **Authentication**: API Key via query parameter (`api_key`)
- **Parameters**:
  - `q`: Query string (city name, URL encoded)
  - `limit`: Number of results (default: 10)
  - `offset`: Pagination offset
  - `rating`: Content rating (fixed: "g")
  - `lang`: Language code (from Locale.current)
- **Response**: JSON com array de GIFs
- **Retry Strategy**: Não implementado (completion com array vazio em caso de erro)
- **Rate Limiting**: Não tratado explicitamente

## Observability & Failure Modes

### Error Handling

1. **Giphy API Failures**:
   - Network errors: Logged to console, completion com array vazio
   - Decoding errors: Logged, completion com array vazio
   - Sem fallback UI específico

2. **App Group Failures**:
   - Fallback para `UserDefaults.standard` se App Group não disponível
   - Widget pode não receber dados se App Group não configurado

3. **GIF Download Failures**:
   - URLSession errors são silenciosamente ignorados
   - Widget tenta carregar do cache, depois tenta download direto

### Logging

- Console logs apenas para erros de rede/decode do Giphy
- Não há sistema de logging estruturado ou métricas

### Failure Modes

- **Offline**: Widget mostra dados cached, app pode não buscar novos GIFs
- **API Key Missing**: GiphyService retorna string vazia, requisições falham silenciosamente
- **App Group Not Configured**: Widget não recebe dados, mostra estado "não configurado"


<!-- Codebase Context for Reference:
# Codebase Context for Documentation



## Symbol Index

## Key Dependencies

...\n-->
