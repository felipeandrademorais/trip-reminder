---
status: unfilled
generated: 2026-01-15
---

# Development Workflow

Outline the day-to-day engineering process for this repository.

## Branching & Releases
- Describe the branching model (e.g., trunk-based, Git Flow).
- Note release cadence and tagging conventions.

## Local Development

### Pré-requisitos
- Xcode 15+ (para SwiftUI e WidgetKit)
- Conta de desenvolvedor Apple (para App Groups)
- Chave de API do Giphy

### Configuração Inicial

1. **App Groups Setup**:
   - Xcode → Project → Target `TripReminder` → Signing & Capabilities
   - Adicionar "App Groups" capability
   - Criar/selecionar grupo: `group.com.trip.reminder`
   - Repetir para target `TripWidgetExtension`

2. **Giphy API Key**:
   - Obter chave em [Giphy Developers](https://developers.giphy.com/)
   - Adicionar ao `Config.xcconfig` como `GiphyApiKey = "sua-chave-aqui"`

3. **Build & Run**:
   - App: Selecionar scheme `TripReminder` → Run (⌘R)
   - Widget: Selecionar scheme `TripWidgetExtension` → Run
   - Build: ⌘B

## Code Review Expectations
- Summarize review checklists and required approvals.
- Reference [AGENTS.md](../../AGENTS.md) for agent collaboration tips.

## Onboarding Tasks

Point newcomers to first issues or starter tickets. Link to internal runbooks or dashboards.


<!-- Codebase Context for Reference:
# Codebase Context for Documentation



## Symbol Index

## Key Dependencies

...\n-->
