---
status: unfilled
generated: 2026-01-15
---

# Testing Strategy

Document how quality is maintained across the codebase.

## Test Types

### Unit Tests
- **Framework**: XCTest (padrão do Xcode)
- **Targets a testar**:
  - `DataManager`: Cálculo de dias, persistência, cache de GIFs
  - `GiphyService`: Parsing de JSON, construção de URLs
  - `WidgetData`: Lógica de carregamento de dados

### Integration Tests
- **Cenários**:
  - Sincronização App ↔ Widget via App Groups
  - Download e cache de GIFs
  - Atualização automática diária de GIFs

### UI Tests
- **SwiftUI Preview**: Usado para desenvolvimento
- **Widget Preview**: Previews para diferentes tamanhos de widget
- **Manual Testing**: Necessário para validar comportamento real do widget

## Running Tests

- **Xcode**: ⌘U (Product → Test)
- **Terminal**: `xcodebuild test -scheme TripReminder -destination 'platform=iOS Simulator,name=iPhone 15'`
- **Coverage**: Xcode → Product → Test → Show Code Coverage

## Quality Gates

- **Cobertura**: Não definida atualmente (projeto em desenvolvimento)
- **Linting**: SwiftLint (se configurado)
- **Formatação**: Swift Format (se configurado)

## Troubleshooting

### Widget não atualiza
- Verificar se App Groups está configurado corretamente em ambos os targets
- Confirmar que `WidgetCenter.reloadAllTimelines()` está sendo chamado após mudanças
- Verificar logs do sistema para erros de widget

### GIFs não aparecem
- Verificar se API Key do Giphy está configurada
- Confirmar conectividade de rede
- Verificar logs de erro do GiphyService
- Validar se App Group container está acessível


<!-- Codebase Context for Reference:
# Codebase Context for Documentation



## Symbol Index

## Key Dependencies

...\n-->
