# Plano para Widgets na Tela Inicial / Tela de Bloqueio (iOS)

> Contexto: o projeto já possui uma extensão WidgetKit (`TripWidgetExtension`) em [`TripWidget.swift`](file:///Users/admin/Documents/code/TripReminder/TripWidget/TripWidget.swift) que hoje suporta os tamanhos `.systemSmall`, `.systemMedium` e `.systemLarge`. Este plano foca em garantir que o widget funcione corretamente na **Home Screen** e também na **tela que mostra a hora** (tela de bloqueio, via Lock Screen widgets).

## 1. Objetivo

-   Garantir que o widget de contagem regressiva:
    -   Possa ser adicionado na **Home Screen**.
    -   Possa ser adicionado na **tela de bloqueio** (Lock Screen) em dispositivos compatíveis (iOS 16+).
    -   Use o mesmo fluxo de dados já existente (App Groups + `UserDefaults` + arquivo GIF compartilhado).

## 2. Revisar configuração atual do Widget

-   Confirmar no Xcode:
    -   Target: **TripWidgetExtension**.
    -   Framework: **WidgetKit** e **SwiftUI** já estão importados (ok).
    -   App Group: `group.com.trip.reminder` configurado tanto no app principal quanto na extensão (já apontado em:
        -   [`DataManager.swift`](file:///Users/admin/Documents/code/TripReminder/TripReminder/DataManager.swift)
        -   [`TripWidget.swift`](file:///Users/admin/Documents/code/TripReminder/TripWidget/TripWidget.swift)
        -   [`TripWidgetExtension.entitlements`](file:///Users/admin/Documents/code/TripReminder/TripWidgetExtension.entitlements))
-   Verificar no **Info.plist** da extensão:
    -   Chave `NSExtension` → `NSExtensionAttributes` → `WKWidgetFamily` contém pelo menos:
        -   `systemSmall`
        -   `systemMedium`
        -   `systemLarge`
    -   Se necessário, adicionar famílias para Lock Screen (ver etapa 3).

## 3. Suporte explícito a Lock Screen widgets (tela que mostra a hora)

Em iOS 16+, widgets de tela de bloqueio usam as famílias **Accessory**:

-   `.accessoryInline` – uma linha de texto abaixo do relógio.
-   `.accessoryCircular` – círculo pequeno com ícone/número.
-   `.accessoryRectangular` – retângulo abaixo do relógio com mais conteúdo.

### 3.1. Atualizar as famílias suportadas no código

-   No `TripWidget` em [`TripWidget.swift`](file:///Users/admin/Documents/code/TripReminder/TripWidget/TripWidget.swift), hoje temos:
    -   `.supportedFamilies([.systemSmall, .systemMedium, .systemLarge])`
-   Plano:
    -   Expandir para incluir famílias de Lock Screen (apenas em iOS 16+), por exemplo:
        -   `.accessoryInline`
        -   `.accessoryCircular`
        -   `.accessoryRectangular`
    -   Manter a compatibilidade com iOS 15, usando condicionais de versão quando necessário.

### 3.2. Atualizar o Info.plist da extensão

-   No `Info.plist` da extensão TripWidget:
    -   Em `NSExtension` → `NSExtensionAttributes` → `WKWidgetFamily`:
        -   Adicionar as entradas correspondentes:
            -   `accessoryInline`
            -   `accessoryCircular`
            -   `accessoryRectangular`
-   Isso garante que o sistema exponha o widget na tela de bloqueio durante a customização.

### 3.3. Verificar opções no Xcode

-   No target **TripWidgetExtension**:
    -   Aba **General** / **Signing & Capabilities**:
        -   Conferir se o tipo é **Widget Extension**.
        -   Conferir se a extensão aparece como disponível para “Lock Screen” (em versões mais novas do Xcode).

## 4. Adaptar o layout para cada tipo de widget

Hoje o layout em [`TripWidgetEntryView`](file:///Users/admin/Documents/code/TripReminder/TripWidget/TripWidget.swift#L72-L111) é focado em widgets grandes da Home Screen. Para Lock Screen, o espaço é bem menor.

### 4.1. Usar `widgetFamily` para decidir o layout

-   Já existe `@Environment(\.widgetFamily) var family`.
-   Plano:
    -   Criar ramificações específicas:
        -   Para `.systemSmall` / `.systemMedium` / `.systemLarge` → manter o layout atual, apenas ajustando detalhes se necessário.
        -   Para `.accessoryInline` → exibir uma frase curta, por exemplo:
            -   `"D-10 para Paris"` ou `"10 dias para a viagem"`.
        -   Para `.accessoryCircular` → exibir apenas o número de dias (e possivelmente um ícone).
        -   Para `.accessoryRectangular` → mostrar número de dias + destino em duas linhas.

### 4.2. Simplificar o uso de imagens na tela de bloqueio

-   Lock Screen widgets não devem tentar carregar GIF completo ou imagens pesadas:
    -   Plano:
        -   Para famílias **Accessory**, evitar o background com GIF:
            -   Usar apenas cores sólidas (ex.: `Color("BrandOrange")`).
            -   Usar texto simples para garantir performance e legibilidade.
        -   Manter o uso de GIF apenas nas famílias `.systemSmall`, `.systemMedium`, `.systemLarge` (Home Screen).

## 5. Garantir que os dados estejam sempre atualizados

-   O `DataManager` já chama `WidgetCenter.shared.reloadAllTimelines()` quando:
    -   `destination` muda.
    -   `tripDate` muda.
    -   `cachedGifURL` muda.
-   Plano:
    -   Manter esse comportamento.
    -   Opcional: caso seja necessário atualizar com mais frequência na tela de bloqueio, ajustar:
        -   A política de timeline em `Provider.getTimeline` (ex.: atualizar a cada 15–30 minutos, respeitando boas práticas de WidgetKit).

## 6. Passos de teste na prática

1. **Compilar e rodar** o app no simulador ou dispositivo físico:
    - Dispositivo com iOS 16+ para Lock Screen widgets.
2. **Configurar uma viagem** dentro do app:
    - Definir destino.
    - Definir data futura.
    - Confirmar que o widget da Home Screen mostra os dados corretamente.
3. **Adicionar o widget à Home Screen**:
    - Pressionar e segurar na Home.
    - Tocar no “+”.
    - Procurar por **TripReminder** / **Trip Countdown**.
    - Adicionar os tamanhos disponíveis.
4. **Adicionar o widget à tela de bloqueio**:
    - Bloquear o iPhone.
    - Pressionar e segurar na tela de bloqueio.
    - Tocar em “Personalizar”.
    - Escolher a área abaixo do relógio ou ao lado (dependendo da família).
    - Selecionar o widget da TripReminder nas famílias **Inline**, **Circular** ou **Rectangular**.
5. **Validar estados diferentes**:
    - Viagem configurada → widget mostra dias e destino.
    - Viagem não configurada → mensagem de configuração (texto curto e compreensível na Lock Screen).

## 7. Possíveis causas para “widget não funciona na tela de início”

Caso, hoje, o widget não apareça ou não funcione na tela que mostra a hora, os motivos mais prováveis são:

-   A extensão ainda **não declara** famílias **Accessory** no:
    -   Código (`.supportedFamilies`).
    -   `Info.plist` (`WKWidgetFamily`).
-   O dispositivo/simulador está em:
    -   Versão de iOS anterior a 16 (sem Lock Screen widgets).
-   O App Group não está configurado corretamente, impedindo o carregamento de dados.

Este plano resolve esses pontos declarando suporte explícito às famílias de Lock Screen, adaptando o layout para o espaço reduzido e garantindo que o fluxo de dados (App → Widget) continue funcionando tanto na Home Screen quanto na tela de bloqueio.
