# Estratégia de Cache de GIF

## Problema Atual
- Widget faz requisições de rede a cada hora para atualizar GIF
- Desperdício de bateria e dados
- Duplicação de lógica entre app e widget

## Solução Proposta

### Arquitetura

```
┌─────────────────┐
│   App (iOS)     │
│                 │
│  DataManager    │──┐
│  - Verifica     │  │
│  - Busca GIF    │  │
│  - Salva cache  │  │
└─────────────────┘  │
                     │ App Group Container
                     │ (group.com.trip.reminder)
┌─────────────────┐  │
│  Widget         │  │
│                 │  │
│  Provider       │──┘
│  - Lê cache     │
│  - Sem rede     │
└─────────────────┘
```

### Responsabilidades

#### App (DataManager)
- ✅ **Única fonte de requisições de rede**
- ✅ Verifica se precisa atualizar quando:
  - App abre (`onAppear` do CountdownView)
  - Usuário ativa atualização automática
  - Detecta que passou um dia desde última atualização
- ✅ Busca GIF da API Giphy
- ✅ Salva no cache compartilhado:
  - Arquivo: `cached_trip_gif.gif` no App Group container
  - Metadata: `tripGifURL` e `lastGifFetchDate` no UserDefaults
- ✅ Atualiza widget após salvar: `WidgetCenter.shared.reloadAllTimelines()`

#### Widget (Provider)
- ✅ **Apenas leitura do cache local**
- ✅ NÃO faz requisições de rede
- ✅ Lê GIF do arquivo cacheado no App Group container
- ✅ Atualiza timeline normalmente (a cada hora) para mostrar dados atualizados
- ✅ Fallback: se cache não existe, mostra cor padrão

### Fluxo de Dados

#### Atualização de GIF (quando necessário)
1. App detecta que precisa atualizar (não atualizado hoje + auto-update habilitado)
2. App faz requisição à API Giphy
3. App baixa o GIF
4. App salva no App Group container: `cached_trip_gif.gif`
5. App atualiza UserDefaults: `tripGifURL` e `lastGifFetchDate`
6. App chama `WidgetCenter.shared.reloadAllTimelines()`
7. Widget recebe atualização e lê novo GIF do cache

#### Leitura de GIF (app e widget)
1. Verifica se arquivo existe no App Group container
2. Se existe, carrega `cached_trip_gif.gif`
3. Se não existe, usa fallback (cor padrão ou GIF antigo do UserDefaults)

### Estrutura de Cache

```
App Group Container (group.com.trip.reminder)
├── cached_trip_gif.gif          # Arquivo binário do GIF
└── (UserDefaults compartilhado)
    ├── tripGifURL                # URL do GIF atual
    ├── lastGifFetchDate          # Timestamp da última atualização
    ├── isAutoGifUpdateEnabled    # Flag de atualização automática
    └── gifSearchTerm             # Termo de busca (opcional)
```

### Quando Atualizar

#### App faz atualização quando:
- ✅ App abre e detecta que não foi atualizado hoje
- ✅ Usuário ativa atualização automática
- ✅ Usuário seleciona manualmente um novo GIF
- ✅ Background refresh (opcional, para melhorar UX)

#### Widget NUNCA atualiza:
- ❌ Não faz requisições de rede
- ❌ Apenas lê do cache existente
- ✅ Atualiza timeline para mostrar dados atualizados (dias restantes, etc)

### Benefícios

1. **Economia de Bateria**: Widget não faz requisições de rede
2. **Economia de Dados**: Apenas app faz download quando necessário
3. **Performance**: Widget carrega instantaneamente do cache local
4. **Simplicidade**: Lógica de rede centralizada no app
5. **Confiabilidade**: Widget funciona mesmo offline

### Implementação

#### Mudanças no Widget
- Remover `checkAndUpdateGifIfNeeded()`
- Remover `fetchGifForWidget()`
- Remover `shouldUpdateGifToday()`
- Simplificar `getTimeline()` para apenas ler cache
- Manter `loadData()` que já lê do cache

#### Mudanças no App
- Manter `checkForDailyGifUpdate()` no `onAppear`
- Adicionar verificação em background (opcional)
- Garantir que `selectGif()` sempre salva no cache
- Garantir que widget é atualizado após salvar

### Background Refresh (Opcional - Futuro)

Para atualizar mesmo quando app não está aberto:
- Usar `BGTaskScheduler` para agendar atualização diária
- Limitação: iOS controla quando executar (não garantido)
- Alternativa: Notificações locais para lembrar usuário de abrir app
