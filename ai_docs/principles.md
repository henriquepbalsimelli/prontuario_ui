# Projeto Desktop Flutter + API Python

## 1. Visão Geral

Este projeto consiste no desenvolvimento de um **aplicativo desktop multiplataforma** utilizando **Flutter (Dart)** que se comunica com uma **API backend em Python (FastAPI)**.

O objetivo é construir uma aplicação distribuída para **Windows e macOS**, mantendo toda a lógica de negócio centralizada no backend.

A comunicação entre cliente e servidor ocorrerá via **API REST utilizando HTTPS**.

---

# 2. Arquitetura Geral

Arquitetura de alto nível:
Flutter Desktop App --HTTPS/REST--> Python API (FastAPI) --> Banco de Dados (PostgreSQL)


Princípios da arquitetura:

- Cliente responsável apenas por **interface e interação**
- Backend responsável por **lógica de negócio**
- API definida como **contrato central do sistema**
- Comunicação tipada via **OpenAPI**

---

# 3. Tecnologias Utilizadas

## Frontend (Desktop)

- Flutter
- Dart
- Dio (HTTP client)
- Riverpod (state management)
- GoRouter (navegação)

## Backend

- FastAPI
- Pydantic
- PostgreSQL
- SQLAlchemy

## Integração API

- OpenAPI
- OpenAPI Generator

---

# 4. Comunicação entre Flutter e API

O aplicativo Flutter se comunicará com a API através de chamadas HTTP REST.

Exemplo de fluxo:

1. Aplicação inicia
2. Usuário realiza login
3. API retorna token JWT
4. Token é armazenado no cliente
5. Chamadas subsequentes incluem o token no header Authorization

Exemplo de header:
Authorization: ```Bearer <jwt_token>```

---

# 5. Geração Automática de Cliente Dart

A API construída em FastAPI gera automaticamente um schema OpenAPI.

Exemplo:
/openapi.json

Este schema será utilizado para gerar automaticamente um **cliente Dart**.

Ferramenta utilizada:

- OpenAPI Generator

Exemplo de geração:
```
openapi-generator generate 
-i http://localhost:8000/openapi.json 
-g dart-dio 
-o flutter_api_client
```

Benefícios:

- Tipagem forte no cliente
- Redução de erros de integração
- Sincronização automática entre API e cliente
- Redução de código manual

---

# 6. Estrutura Inicial do Projeto Flutter

Estrutura recomendada:
```
lib/
main.dart

core/
api/
api_client.dart

config/
app_config.dart

features/
users/
models/
services/
screens/

shared/
widgets/
utils/
```

Objetivos dessa estrutura:

- Separação clara de responsabilidades
- Modularização por feature
- Facilitar manutenção e crescimento do projeto

---

# 7. Autenticação

Sistema de autenticação baseado em **JWT**.

Fluxo:

1. Usuário envia credenciais
2. API valida credenciais
3. API retorna token JWT
4. Token armazenado com segurança no cliente
5. Token enviado em todas as requisições

Armazenamento seguro no Flutter:

- flutter_secure_storage

---

# 8. Distribuição da Aplicação

O Flutter permite gerar executáveis nativos.

### Windows
```flutter build windows
```

### macOS
```flutter build macos
```

Distribuição:

- Windows: installer (.exe)
- macOS: dmg ou pkg

---

# 9. Versionamento da API

A API seguirá versionamento por path.

Exemplo:
/api/v1
/api/v2

Isso permite manter compatibilidade entre versões do cliente e backend.

---

# 10. Segurança

Medidas de segurança previstas:

- HTTPS obrigatório
- Autenticação JWT
- Validação de entrada via Pydantic
- Rate limiting
- Controle de acesso por usuário

---

# 11. Possíveis Evoluções Futuras

- Sincronização offline
- Cache local
- Atualização automática do aplicativo
- Versão mobile (Flutter permite reaproveitamento de código)
- Telemetria e observabilidade

---

# 12. Próximos Passos

1. Criar projeto Flutter inicial
2. Estruturar pastas base
3. Implementar cliente HTTP
4. Implementar autenticação
5. Integrar geração automática de cliente via OpenAPI
6. Criar primeiras telas
7. Configurar pipeline de build

---

# 13. Objetivo do MVP

O MVP deverá permitir:

- Login do usuário
- Comunicação com API
- Visualização de dados principais
- Estrutura modular preparada para expansão

---

# 14. Princípios de Desenvolvimento

- Backend como **fonte única de verdade**
- Cliente leve e desacoplado
- API como contrato formal
- Tipagem forte entre backend e frontend
- Estrutura modular e escalável