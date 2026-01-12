---
status: unfilled
generated: 2026-01-15
---

# Glossary & Domain Concepts

List project-specific terminology, acronyms, domain entities, and user personas.

## Type Definitions
- *No exported type definitions found.*

## Enumerations
- *No enums detected.*

## Core Terms

- **Trip/Destino**: A viagem que o usuário está planejando. Composta por destino (cidade) e data.
- **Countdown/Contagem Regressiva**: Cálculo de dias restantes até a data da viagem.
- **GIF Candidate**: Objeto representando um GIF do Giphy com URLs de preview e original.
- **App Group**: Mecanismo do iOS para compartilhar dados entre app e extensões (widget).
- **Timeline Provider**: Componente do WidgetKit que gerencia quando o widget deve atualizar.
- **Widget Family**: Tamanhos de widget suportados (`.systemSmall`, `.systemMedium`, `.systemLarge`, `.accessoryInline`, etc.)

## Acronyms & Abbreviations

- **MVVM**: Model-View-ViewModel (padrão arquitetural usado)
- **API**: Application Programming Interface (Giphy API)
- **i18n**: Internacionalização (suporte a múltiplos idiomas)
- **UI**: User Interface
- **URL**: Uniform Resource Locator

## Personas / Actors

### Usuário Principal
- **Objetivo**: Acompanhar contagem regressiva para viagem planejada
- **Workflow**: 
  1. Abre app pela primeira vez
  2. Configura destino e data nas configurações
  3. Seleciona GIF relacionado ao destino
  4. Visualiza contagem regressiva na tela principal
  5. Adiciona widget à tela de início
- **Pain Points**: 
  - Esquecer quando é a viagem
  - Não ter motivação visual para a viagem

## Domain Rules & Invariants

1. **Data de Viagem**: 
   - Deve ser uma data válida no futuro (não validado explicitamente)
   - Cálculo de dias: `max(0, days_between(today, trip_date))`

2. **Estado de Configuração**:
   - App considerado "configurado" se `destination` não está vazio
   - Widget mostra mensagem de configuração se `tripDate` timestamp <= 0

3. **GIF Selection**:
   - Usuário pode buscar e selecionar GIFs manualmente
   - Opção de atualização automática diária (se habilitada)
   - GIF é cacheado localmente no App Group container

4. **Localização**:
   - Suporte a Inglês (en) e Português (pt-BR)
   - Giphy API usa parâmetro `lang` baseado no locale do dispositivo

5. **Widget Updates**:
   - Timeline atualiza a cada hora
   - Reload manual via `WidgetCenter.reloadAllTimelines()` após mudanças no app


<!-- Codebase Context for Reference:
# Codebase Context for Documentation



## Symbol Index

## Key Dependencies

...\n-->
