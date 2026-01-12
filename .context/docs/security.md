---
status: unfilled
generated: 2026-01-15
---

# Security & Compliance Notes

Capture the policies and guardrails that keep this project secure and compliant.

## Authentication & Authorization

- **Nenhuma autenticação de usuário**: App não requer login
- **Dados locais**: Todas as informações (destino, data, GIF) são armazenadas localmente no dispositivo
- **App Groups**: Usa identificador compartilhado `group.com.trip.reminder` para comunicação app ↔ widget

## Secrets & Sensitive Data

### Giphy API Key
- **Armazenamento**: `Config.xcconfig` → `GiphyApiKey`
- **Acesso**: Bundle.main.object(forInfoDictionaryKey:)
- **⚠️ ATENÇÃO**: 
  - Não commitar `Config.xcconfig` com chave real no repositório
  - Usar variáveis de ambiente ou build configurations diferentes para dev/prod
  - Considerar usar Keychain para produção (não implementado atualmente)

### Dados do Usuário
- **Destino da viagem**: Armazenado em UserDefaults (App Group)
- **Data da viagem**: Timestamp em UserDefaults
- **GIF selecionado**: URL string + arquivo cacheado no App Group container
- **Classificação**: Dados pessoais não sensíveis (preferências de viagem)

### App Group Security
- **Container**: `FileManager.containerURL(forSecurityApplicationGroupIdentifier:)`
- **Acesso**: Limitado a app e extensões com mesmo App Group ID
- **Isolamento**: Dados não acessíveis por outros apps

## Compliance & Policies

### Privacidade
- **Dados coletados**: Apenas dados fornecidos pelo usuário (destino, data)
- **Dados compartilhados**: Nenhum (tudo local)
- **Política de Privacidade**: Não implementada (considerar adicionar)

### GDPR (se aplicável)
- Dados armazenados localmente, não enviados para servidores externos
- Usuário pode deletar app para remover todos os dados

### Apple App Store
- Requer política de privacidade se app coleta dados
- App Groups requer configuração adequada de capabilities

## Incident Response

### Vulnerabilidades Conhecidas

1. **API Key em Config.xcconfig**:
   - **Risco**: Exposição de chave se arquivo commitado
   - **Mitigação**: Usar `.gitignore` ou variáveis de ambiente

2. **Falta de validação de entrada**:
   - **Risco**: Usuário pode inserir dados inválidos
   - **Mitigação**: Adicionar validação de data futura, sanitização de strings

3. **Erros silenciosos**:
   - **Risco**: Falhas de rede/API não são comunicadas ao usuário
   - **Mitigação**: Implementar tratamento de erros com feedback visual

### Incident Response Process
- **Não há processo formal definido** (projeto em desenvolvimento)
- **Recomendação**: Estabelecer processo para:
  - Rotação de API keys se comprometidas
  - Notificação de usuários se necessário
  - Análise pós-incidente


<!-- Codebase Context for Reference:
# Codebase Context for Documentation



## Symbol Index

## Key Dependencies

...\n-->
