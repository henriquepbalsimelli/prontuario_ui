# Plano e Checklist de Próximas Entregas da UI

## Objetivo

Organizar a evolução da UI do prontuário dermatológico em uma sequência de entregas funcionais coerente com:

- o núcleo clínico do produto
- a navegação já implementada
- as diretrizes descritas em `principles.md` e `usability.md`

---

## Plano de Execução

### Sprint 1: Navegação e contexto global

Objetivo: corrigir o fluxo-base da aplicação antes de aprofundar os módulos.

- Tornar o paciente selecionado um contexto opcional global
- Permitir acesso direto a `Agenda` e `Fotos Gerais` sem exigir seleção prévia de paciente
- Fazer o módulo `Prontuário` abrir com busca/lista de pacientes dentro do próprio módulo
- Ajustar os redirecionamentos para respeitar o módulo inicial salvo pelo médico
- Separar a lógica de sessão/navegação da lógica de dados clínicos

Entregável esperado:

- navegação consistente com o produto
- seleção de paciente ocorrendo no fluxo clínico, e não como bloqueio global

### Sprint 2: Módulo Prontuário

Objetivo: entregar o primeiro fluxo clínico realmente utilizável.

- Criar a tela de entrada do `Prontuário` com busca, ordenação e lista de pacientes
- Criar o layout de detalhe do paciente com navegação lateral interna
- Implementar `Resumo do Prontuário`
- Implementar `Dados do Paciente`
- Implementar `Consultas` como área separada
- Implementar `Evoluções` com histórico por data e ação para nova evolução clínica
- Implementar comparação entre evoluções selecionadas

Entregável esperado:

- prontuário navegável de ponta a ponta
- fluxo clínico principal funcionando

### Sprint 3: Registros Fotográficos

Objetivo: entregar o segundo fluxo central do produto.

- Implementar `Registros Fotográficos > Fotos` no contexto do paciente
- Exibir grid de imagens com tags clicáveis
- Adicionar carrossel ou área de comparação para imagens selecionadas
- Implementar upload de imagem com associação de tags
- Preparar a estrutura de `Mapeamento` para evolução posterior

Entregável esperado:

- fluxo de fotos utilizável no prontuário
- base pronta para expansão para comparação e mapeamento corporal

### Sprint 4: Módulos transversais

Objetivo: fechar os fluxos operacionais fora do detalhe do paciente.

- Implementar `Fotos Gerais` como visão global do médico
- Implementar filtro lateral por tags em `Fotos Gerais`
- Permitir abertura do contexto do paciente a partir de uma foto
- Implementar `Agenda Semanal` como visão operacional principal
- Implementar visões mensal e anual da agenda
- Fazer clique em agendamento abrir o prontuário do paciente
- Implementar criação e edição rápida de agendamentos

Entregável esperado:

- operação transversal da clínica coberta
- integração natural entre agenda, fotos e prontuário

---

## Checklist de Próximas Entregas Funcionais

- [ ] Ajustar roteamento para não exigir paciente em `Agenda` e `Fotos Gerais`
- [ ] Transformar a seleção de paciente em fluxo interno do módulo `Prontuário`
- [ ] Criar tela real de busca/lista de pacientes no `Prontuário`
- [ ] Criar tela de detalhe do paciente com menu lateral clínico
- [ ] Implementar `Resumo do Prontuário`
- [ ] Implementar `Dados do Paciente`
- [ ] Implementar `Consultas` como área separada
- [ ] Implementar `Evoluções` com ação para nova evolução clínica
- [ ] Implementar comparação entre evoluções por data
- [ ] Implementar `Documentos` com templates básicos
- [ ] Implementar `Linha do Tempo` com inserção manual de procedimento
- [ ] Implementar `Registros Fotográficos` com grid, tags e carrossel
- [ ] Implementar upload de imagem com tags
- [ ] Implementar `Fotos Gerais` com listagem central e filtro lateral por tags
- [ ] Implementar abertura do contexto do paciente a partir de `Fotos Gerais`
- [ ] Implementar `Agenda Semanal`
- [ ] Implementar abertura do prontuário a partir do agendamento
- [ ] Implementar visões mensal e anual da agenda
- [ ] Implementar criação e edição rápida de agendamentos
- [ ] Refatorar controladores para separar sessão, navegação e dados clínicos

---

## Ordem de Prioridade Recomendada

1. Navegação e contexto do paciente
2. Prontuário: busca, resumo e dados
3. Consultas
4. Evoluções
5. Registros fotográficos
6. Fotos gerais
7. Agenda
8. Documentos, linha do tempo e mapeamento
