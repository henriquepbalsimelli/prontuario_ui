# Backlog Técnico da UI

## Objetivo

Traduzir o plano funcional da UI em backlog técnico executável dentro da estrutura atual de `prontuario_ui/lib`.

Este backlog está organizado por épicos, histórias e tarefas técnicas, priorizando:

- correção do fluxo de navegação
- consolidação do módulo `Prontuário`
- aprofundamento dos fluxos fotográficos
- fechamento dos módulos transversais

---

## Épico 1: Navegação e contexto clínico

### História 1.1: Remover o bloqueio global por paciente selecionado

Resultado esperado:

- `Agenda` e `Fotos Gerais` acessíveis sem seleção prévia de paciente
- `Prontuário` passa a ser o local principal de escolha do paciente

Arquivos-alvo:

- `prontuario_ui/lib/app/router/app_router.dart`
- `prontuario_ui/lib/app/shell/app_shell.dart`
- `prontuario_ui/lib/app/session/app_session_controller.dart`
- `prontuario_ui/lib/app/navigation/app_module_config.dart`

Tarefas:

- Ajustar regras de `redirect` para não forçar `/selecionar-paciente` globalmente
- Definir quando o contexto de paciente é obrigatório por rota/seção
- Manter `selectedPatient` apenas como estado contextual quando houver paciente ativo
- Revisar CTA de “Trocar paciente” no shell para não assumir que sempre existe paciente selecionado
- Garantir que o módulo inicial após login respeite a ordem salva sem bloqueio clínico

### História 1.2: Separar responsabilidades do controller principal

Resultado esperado:

- reduzir acoplamento entre sessão, navegação e dados clínicos

Arquivos-alvo:

- `prontuario_ui/lib/app/session/app_session_controller.dart`
- nova pasta sugerida: `prontuario_ui/lib/app/controllers/`
- nova pasta sugerida: `prontuario_ui/lib/features/**/controllers/`

Tarefas:

- Extrair responsabilidades de autenticação para um controller ou service próprio
- Extrair preferências de dashboard/navegação para um controller próprio
- Extrair carregamento de pacientes/consultas/imagens/lesões para camadas por feature
- Preservar a API pública mínima necessária para o roteador e shell

---

## Épico 2: Entrada real do módulo Prontuário

### História 2.1: Criar a home do módulo Prontuário com busca e lista de pacientes

Resultado esperado:

- ao entrar em `Prontuário`, o médico vê busca, ordenação e lista de pacientes
- ao clicar em um paciente, abre o detalhe clínico

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/prontuario_home_page.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/prontuario_patient_search.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/prontuario_patient_list.dart`
- `prontuario_ui/lib/app/router/app_router.dart`
- `prontuario_ui/lib/app/navigation/app_module_config.dart`

Tarefas:

- Criar a rota-base funcional do módulo `Prontuário`
- Reaproveitar a lógica de busca/listagem existente em `patient_selection_page.dart`
- Adaptar UX para o contexto do módulo clínico, não mais como etapa isolada
- Implementar estado vazio, loading e erro
- Permitir navegação para o detalhe do paciente

### História 2.2: Criar o layout do detalhe do paciente

Resultado esperado:

- estrutura estável para todas as subáreas clínicas do prontuário

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/patient_record_page.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/patient_record_sidebar.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/patient_record_header.dart`

Tarefas:

- Criar layout com header do paciente e navegação lateral interna
- Definir rotas internas ou estado local para subabas clínicas
- Garantir adaptação responsiva para larguras menores
- Centralizar o contexto do paciente selecionado nessa área

---

## Épico 3: Resumo e dados do paciente

### História 3.1: Implementar `Resumo do Prontuário`

Resultado esperado:

- Ainda será definido

### História 3.2: Implementar `Dados do Paciente`

Resultado esperado:

- leitura clara do cadastro clínico-base
- estrutura pronta para futura edição

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/sections/patient_data_section.dart`
- `prontuario_ui/lib/app/session/patient_context.dart`

Tarefas:

- Organizar dados pessoais e contatos em blocos legíveis
- Definir campos ainda ausentes no modelo de UI
- Preparar componente para modo leitura e modo edição
- Mapear claramente lacunas entre resposta da API e necessidade de tela

### História 3.3: Implementar `Consultas`

Resultado esperado:

- área própria para atendimentos médicos, separada das evoluções clínicas

Documento detalhado:

- `prontuario_ui/ai_docs/features/task_consultations_ui.md`

Tarefas:

- Adicionar `Consultas` ao menu lateral do prontuário
- Implementar lista, detalhe, criação e edição de consultas
- Exibir evoluções vinculadas sem incorporá-las ao modelo da consulta
- Permitir navegação da consulta para a evolução vinculada

---

## Épico 4: Evoluções clínicas

### História 4.1: Implementar lista cronológica de evoluções

Resultado esperado:

- histórico clínico legível por data

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/sections/patient_evolutions_section.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/evolution_timeline_list.dart`

Tarefas:

- Renderizar evoluções reais em ordem cronológica
- Exibir resumo clínico por item
- Criar seleção visual da evolução ativa
- Tratar estados de lista vazia e erro

### História 4.2: Implementar criação de nova evolução clínica

Resultado esperado:

- CTA claro para iniciar nova evolução clínica

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/new_evolution_form.dart`
- controller/service clínico correspondente

Tarefas:

- Criar botão de adição de nova evolução
- Montar formulário de evolução clínica
- Definir payload mínimo para integração com backend
- Preparar submissão e feedback visual

### História 4.3: Implementar comparação entre evoluções

Resultado esperado:

- médico consegue selecionar datas e comparar resumos clínicos

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/evolution_comparison_carousel.dart`

Tarefas:

- Permitir selecionar evoluções anteriores por data
- Exibir cards comparativos lado a lado ou em carrossel
- Destacar data e pontos principais de cada evolução
- Garantir boa leitura em desktop antes de adaptar para telas menores

---

## Épico 5: Documentos e linha do tempo

### História 5.1: Implementar base da seção `Documentos`

Resultado esperado:

- primeira versão funcional para templates clínicos

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/sections/patient_documents_section.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/document_template_list.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/document_editor_panel.dart`

Tarefas:

- Criar lista de templates iniciais: receituário, atestado, encaminhamento
- Criar área de edição/preview
- Preparar ação de impressão
- Deixar integração com Memed explicitamente marcada como dependência futura

### História 5.2: Implementar base da seção `Linha do Tempo`

Resultado esperado:

- visão cronológica resumida do acompanhamento do paciente

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/sections/patient_timeline_section.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/procedure_timeline.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/new_procedure_form.dart`

Tarefas:

- Criar lista temporal de procedimentos e eventos
- Permitir adição manual de procedimento
- Reservar campo para associação com foto ou marcação
- Preparar estrutura para futura entrada de desenho anatômico

---

## Épico 6: Registros fotográficos do paciente

### História 6.1: Implementar grid e filtragem por tags

Resultado esperado:

- imagens do paciente com filtragem simples e navegação visual

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/sections/patient_photos_section.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/photo_tag_bar.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/photo_grid.dart`

Tarefas:

- Exibir grid de imagens do paciente
- Criar barra de tags clicáveis acima do grid
- Aplicar filtragem local por tags
- Destacar estado de filtro ativo

### História 6.2: Implementar carrossel ou área de comparação

Resultado esperado:

- clique em imagem adiciona item a uma área de comparação visual

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/photo_comparison_strip.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/photo_viewer_panel.dart`

Tarefas:

- Permitir seleção de imagens a partir do grid
- Exibir imagens selecionadas em faixa comparativa
- Permitir remoção da seleção
- Preparar suporte para comparação lado a lado em etapa posterior

### História 6.3: Implementar upload com tags

Resultado esperado:

- médico consegue adicionar nova imagem já classificada

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/photo_upload_panel.dart`
- controller/service de imagens correspondente

Tarefas:

- Criar fluxo de seleção de arquivo
- Preparar integração com endpoint de upload
- Criar formulário de tags associadas
- Atualizar grid após upload bem-sucedido

### História 6.4: Preparar estrutura da área de mapeamento

Resultado esperado:

- base de layout pronta mesmo sem UX final fechada

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/prontuario/widgets/body_mapping_placeholder.dart`

Tarefas:

- Criar seção reservada para mapeamento anatômico
- Explicitar que a UX ainda está em definição
- Deixar o componente desacoplado do restante da galeria

---

## Épico 7: Fotos Gerais

### História 7.1: Implementar visão global de fotos do médico

Resultado esperado:

- tela transversal com acervo global e dados resumidos

Arquivos-alvo:

- `prontuario_ui/lib/features/photos/general_photos_page.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/photos/widgets/general_photos_table.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/photos/widgets/general_photos_filters.dart`

Tarefas:

- Substituir placeholder atual por listagem real
- Exibir foto, paciente, data e resumo de metadados
- Criar painel lateral de tags
- Implementar busca de tags

### História 7.2: Abrir contexto do paciente a partir da foto global

Resultado esperado:

- foto global vira ponto de entrada para o prontuário

Arquivos-alvo:

- `prontuario_ui/lib/features/photos/general_photos_page.dart`
- `prontuario_ui/lib/app/router/app_router.dart`
- controller de navegação/contexto

Tarefas:

- Permitir seleção de paciente a partir da linha/foto clicada
- Atualizar contexto clínico ativo
- Navegar para a área correta do prontuário

---

## Épico 8: Agenda

### História 8.1: Implementar visão semanal

Resultado esperado:

- agenda operacional utilizável como primeira versão

Arquivos-alvo:

- `prontuario_ui/lib/features/agenda/agenda_page.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/agenda/widgets/weekly_calendar_grid.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/agenda/widgets/month_mini_calendar.dart`

Tarefas:

- Criar grade semanal por dia da semana
- Exibir horários ocupados e livres
- Exibir mini calendário mensal de navegação
- Garantir leitura confortável em desktop

### História 8.2: Implementar criação e edição rápida de agendamento

Resultado esperado:

- médico consegue registrar horários diretamente na agenda

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/agenda/widgets/appointment_editor_panel.dart`

Tarefas:

- Criar formulário de horário e paciente
- Permitir inserir, editar e reagendar
- Preparar integração com backend ou mock intermediário

### História 8.3: Abrir prontuário a partir do agendamento

Resultado esperado:

- agenda conectada ao fluxo clínico

Arquivos-alvo:

- `prontuario_ui/lib/features/agenda/agenda_page.dart`
- `prontuario_ui/lib/app/router/app_router.dart`

Tarefas:

- Fazer clique no paciente da agenda abrir o prontuário
- Atualizar o contexto ativo do paciente
- Navegar preferencialmente para `Resumo do Prontuário`

### História 8.4: Implementar visões mensal e anual

Resultado esperado:

- camada complementar de planejamento

Arquivos-alvo:

- novo arquivo sugerido: `prontuario_ui/lib/features/agenda/widgets/monthly_calendar_overview.dart`
- novo arquivo sugerido: `prontuario_ui/lib/features/agenda/widgets/yearly_calendar_overview.dart`

Tarefas:

- Criar visualização mensal
- Criar visualização anual
- Sincronizar navegação entre semanal, mensal e anual

---

## Débitos técnicos transversais

### Estado e arquitetura

- [ ] Definir padrão de gerenciamento de estado por feature
- [ ] Reduzir dependência direta do `Openapi` na camada de widgets
- [ ] Criar serviços de domínio da UI por módulo

### Design system local

- [ ] Consolidar tokens visuais além de `app_theme.dart`
- [ ] Criar biblioteca mínima de cards, banners, filtros, tabelas e painéis clínicos
- [ ] Padronizar estados de loading, empty state e error state

### Testes

- [ ] Adicionar testes de navegação do roteador
- [ ] Adicionar testes de widgets dos fluxos críticos
- [ ] Preparar mocks de API para consultas, imagens, lesões e pacientes

---

## Ordem sugerida de implementação

1. Épico 1: Navegação e contexto clínico
2. Épico 2: Entrada real do módulo Prontuário
3. Épico 3: Resumo e dados do paciente
4. Épico 4: Evoluções clínicas
5. Épico 6: Registros fotográficos do paciente
6. Épico 7: Fotos Gerais
7. Épico 8: Agenda
8. Épico 5: Documentos e linha do tempo

---

## Observação prática

Antes de iniciar a implementação pesada dos épicos 3 a 8, vale estabilizar um diretório mais explícito para o domínio clínico na UI, por exemplo:

- `prontuario_ui/lib/features/prontuario/`
- `prontuario_ui/lib/features/prontuario/sections/`
- `prontuario_ui/lib/features/prontuario/widgets/`
- `prontuario_ui/lib/features/prontuario/controllers/`

Isso reduz a chance de continuar expandindo a tela genérica de `module_section_page.dart` além do ponto saudável.
