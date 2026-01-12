---
status: unfilled
generated: 2026-01-15
---

# Tooling & Productivity Guide

Collect the scripts, automation, and editor settings that keep contributors efficient.

## Required Tooling

- **Xcode 15+**: IDE principal, necessário para desenvolvimento iOS
- **iOS Simulator**: Para testar app e widgets sem dispositivo físico
- **Apple Developer Account**: Para configurar App Groups e assinatura de código

## Recommended Automation

### Build Scripts
- **Fastlane** (opcional): Para automação de build e deploy
- **SwiftLint**: Para manter consistência de código (se configurado)
- **SwiftFormat**: Para formatação automática (se configurado)

### Pre-commit Hooks
- Validar que App Group está configurado antes de commit
- Verificar se API Key não está hardcoded no código

## IDE / Editor Setup

### Xcode Extensions/Plugins
- **SwiftLint**: Integração para linting em tempo real
- **InjectionIII**: Hot reload para SwiftUI (desenvolvimento)

### Xcode Settings
- **Code Signing**: Configurar App Groups em ambos os targets
- **Build Configurations**: Usar `Config.xcconfig` para API keys
- **Scheme Configuration**: Separar schemes para app e widget

### Snippets Úteis
- SwiftUI view templates
- Widget provider templates

## Productivity Tips

### Simulator Shortcuts
- ⌘R: Run
- ⌘B: Build
- ⌘U: Test
- ⌘K: Clean build folder

### Widget Development
- Usar Previews do Xcode para testar diferentes tamanhos rapidamente
- Widget Gallery no Simulator para adicionar widgets facilmente
- Logs do widget aparecem no Console do Xcode quando rodando widget scheme

### Debugging
- **App Groups**: Verificar dados em `~/Library/Group Containers/group.com.trip.reminder/`
- **Widget Timeline**: Usar WidgetKit debugging tools no Xcode
- **Network**: Usar Network Link Conditioner para simular condições de rede


<!-- Codebase Context for Reference:
# Codebase Context for Documentation



## Symbol Index

## Key Dependencies

...\n-->
