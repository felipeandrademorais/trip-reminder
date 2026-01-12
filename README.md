# TripReminder

TripReminder é um aplicativo iOS desenvolvido em SwiftUI que ajuda os usuários a acompanhar a contagem regressiva para suas próximas viagens. O app oferece uma experiência visual rica com GIFs animados relacionados ao destino e inclui suporte completo a Widgets para a tela de início e widgets da tela de bloqueio (iOS 16+).

## 🚀 Funcionalidades

### 📱 Aplicativo Principal
- **Contagem Regressiva**: Exibe dias restantes para a viagem com destaque visual.
- **Integração com Giphy**:
  - Busca automática de GIFs baseada na cidade de destino.
  - Suporte a localização (`lang` parameter) para trazer conteúdo culturalmente relevante.
  - Seleção de GIFs: O usuário pode escolher seu GIF favorito entre várias opções.
  - Paginação ("Carregar Mais") para explorar mais opções.
- **Layout Responsivo**: Interface adaptável para diferentes tamanhos de tela.
- **Multilíngue**: Suporte completo para Inglês (en) e Português (pt-BR).
- **Estado Vazio**: Interface amigável instruindo o usuário quando nenhuma viagem está configurada.

### 🧩 Widgets (TripWidget)
- **Suporte a Tamanhos**: Compatível com widgets Pequeno (Small), Médio (Medium) e Grande (Large) na Home Screen, além de widgets da tela de bloqueio nas variantes Inline, Circular e Retangular (iOS 16+).
- **Dados Compartilhados**: Utiliza `App Groups` para sincronizar instantaneamente dados entre o app e o widget.
- **Design Adaptativo**: Layouts específicos otimizados para cada tamanho de widget (`.systemSmall`, `.systemMedium`, `.systemLarge`, `.accessoryInline`, `.accessoryCircular`, `.accessoryRectangular`).
- **Tratamento de Erros**: Exibe mensagens claras no widget caso o app não esteja configurado.

## 🛠️ Estrutura Técnica

O projeto está estruturado em dois targets principais:

### 1. TripReminder (App Target)
- **`ContentView.swift`**: View principal. Gerencia a exibição condicional (Configurado vs Vazio) e apresenta a contagem regressiva.
- **`DataManager.swift`**: Camada de dados. Responsável por salvar as configurações (Destino, Data, GIF selecionado) em `UserDefaults` compartilhado via App Group. Contém a lógica de cálculo de dias.
- **`GiphyService.swift`**: Camada de Networking. Realiza chamadas à API do Giphy, gerenciando paginação e localização.
- **`Localizable.strings`**: Arquivos de internacionalização (en/pt-BR).

### 2. TripWidgetExtension (Widget Target)
- **`TripWidget.swift`**: Implementação principal do Widget.
  - `Provider`: Gerencia a timeline de atualização do widget.
  - `WidgetData`: Struct de dados espelhada para leitura do App Group.
  - `TripWidgetEntryView`: View SwiftUI do widget com lógica condicional baseada em `isConfigured` e `@Environment(\.widgetFamily)`.
- **`TripWidgetBundle.swift`**: Ponto de entrada da extensão do widget.

## ⚙️ Configuração e Instalação

### Pré-requisitos
- Xcode 15+
- Conta de desenvolvedor Apple (para App Groups e Assinatura)
- Chave de API do Giphy

### Passos para Configuração

1. **App Groups**:
   - No Xcode, selecione o projeto -> Target `TripReminder` -> Signing & Capabilities.
   - Adicione o Capability "App Groups".
   - Crie/Selecione um grupo (ex: `group.com.trip.reminder`).
   - Repita o processo para o target `TripWidgetExtension`.
   - **Importante**: Atualize a string do suiteName em `DataManager.swift` e `TripWidget.swift` se usar um identificador diferente.

2. **API do Giphy**:
   - Obtenha uma chave em [Giphy Developers](https://developers.giphy.com/).
   - Abra `TripReminder/GiphyService.swift`.
   - Substitua o valor da variável `apiKey` pela sua chave.

3. **Execução**:
   - Selecione o esquema `TripReminder` para rodar o app.
   - Selecione o esquema `TripWidgetExtension` para depurar o widget especificamente.

## 🎨 Localização

O app suporta automaticamente o idioma do dispositivo.
- **Arquivos**: `Localizable.strings` em `TripReminder` e `TripWidget`.
- **Chaves Importantes**:
  - `configure_widget_message`: Mensagem de estado vazio.
  - `days_remaining_label`: Rótulo da contagem.

## 📝 Notas de Desenvolvimento
- O widget verifica a configuração através da propriedade computada `isConfigured` baseada na existência de uma data de viagem válida.
- As imagens dos GIFs são cacheadas localmente ou passadas via `Data` para garantir performance e economia de rede no Widget.
