import 'package:flutter/material.dart';

const prontuarioModuleId = 'prontuarios';
const prontuarioModuleBaseRoute = '/prontuario';
const prontuarioPatientSelectionPathSegment = 'pacientes';
const prontuarioPatientSelectionRoute =
    '$prontuarioModuleBaseRoute/$prontuarioPatientSelectionPathSegment';
const prontuarioSummaryRoute = '$prontuarioModuleBaseRoute/resumo';

class AppModuleDefinition {
  const AppModuleDefinition({
    required this.id,
    required this.label,
    required this.icon,
    required this.baseRoute,
    required this.summary,
    required this.sections,
  });

  final String id;
  final String label;
  final IconData icon;
  final String baseRoute;
  final String summary;
  final List<AppSectionDefinition> sections;

  String get defaultRoute => sections.first.routeForModule(baseRoute);
}

class AppSectionDefinition {
  const AppSectionDefinition({
    required this.id,
    required this.label,
    required this.pathSegment,
    required this.title,
    required this.description,
    required this.panelTitle,
    required this.panelItems,
    required this.insightTitle,
    required this.insightBody,
  });

  final String id;
  final String label;
  final String pathSegment;
  final String title;
  final String description;
  final String panelTitle;
  final List<String> panelItems;
  final String insightTitle;
  final String insightBody;

  String routeForModule(String baseRoute) => '$baseRoute/$pathSegment';
}

const appModules = <AppModuleDefinition>[
  AppModuleDefinition(
    id: 'prontuarios',
    label: 'Prontuário',
    icon: Icons.folder_open_outlined,
    baseRoute: '/prontuario',
    summary: '',
    sections: [
      AppSectionDefinition(
        id: 'resumo',
        label: 'Resumo',
        pathSegment: 'resumo',
        title: 'Resumo do Prontuário',
        description:
            'Visão inicial do paciente com os principais atalhos e eventos recentes.',
        panelTitle: 'Blocos prioritários desta seção',
        panelItems: [
          'Últimas evoluções e registros clínicos',
          'Atalhos para fotos, documentos e linha do tempo',
          'Sinais rápidos do paciente e status do atendimento',
        ],
        insightTitle: 'Objetivo desta tela',
        insightBody:
            'Funcionar como porta de entrada do prontuário sem exigir navegação profunda logo no primeiro clique.',
      ),
      AppSectionDefinition(
        id: 'dados',
        label: 'Dados',
        pathSegment: 'dados',
        title: 'Dados do Paciente',
        description:
            'Cadastro-base e identificação do paciente em um fluxo de edição contínuo.',
        panelTitle: 'Conteúdo previsto',
        panelItems: [
          'Dados pessoais e contatos',
          'Informações clínicas essenciais',
          'Campos de apoio para anamnese e acompanhamento',
        ],
        insightTitle: 'Critério de uso',
        insightBody:
            'A seção deve priorizar clareza e edição rápida, reduzindo fricção para atualização cadastral.',
      ),
      AppSectionDefinition(
        id: 'consultas',
        label: 'Consultas',
        pathSegment: 'consultas',
        title: 'Consultas',
        description:
            'Atendimentos médicos registrados separadamente das evoluções clínicas.',
        panelTitle: 'Estrutura prevista',
        panelItems: [
          'Lista de consultas por data',
          'Abertura de detalhes e condutas',
          'Relação opcional com evoluções vinculadas',
        ],
        insightTitle: 'Separação de domínio',
        insightBody:
            'Consulta e evolução clínica precisam coexistir sem compartilhar a mesma fonte de dados.',
      ),
      AppSectionDefinition(
        id: 'evolucoes',
        label: 'Evoluções',
        pathSegment: 'evolucoes',
        title: 'Evoluções',
        description:
            'Registro longitudinal das consultas, anotações clínicas e comparações por data.',
        panelTitle: 'Estrutura prevista',
        panelItems: [
          'Linha de registros por data',
          'Abertura rápida de nova evolução',
          'Comparação visual entre atendimentos anteriores',
        ],
        insightTitle: 'Leitura principal',
        insightBody:
            'O foco aqui é histórico clínico contínuo, com leitura rápida da progressão do caso.',
      ),
      AppSectionDefinition(
        id: 'documentos',
        label: 'Documentos',
        pathSegment: 'documentos',
        title: 'Documentos',
        description:
            'Receituário, encaminhamentos, atestados e documentos operacionais do atendimento.',
        panelTitle: 'Itens centrais',
        panelItems: [
          'Templates reutilizáveis por documento',
          'Área de edição/visualização antes da impressão',
          'Histórico de emissão e reaproveitamento de modelos',
        ],
        insightTitle: 'Intenção funcional',
        insightBody:
            'A tela precisa servir tanto para produção rápida de documentos quanto para rastreabilidade posterior.',
      ),
      AppSectionDefinition(
        id: 'linha-do-tempo',
        label: 'Linha do Tempo',
        pathSegment: 'linha-do-tempo',
        title: 'Linha do Tempo',
        description:
            'Histórico condensado de procedimentos, eventos e marcos relevantes do acompanhamento.',
        panelTitle: 'Pontos de atenção',
        panelItems: [
          'Registro manual de procedimentos',
          'Marcação por data com contexto resumido',
          'Ligação com fotos ou representações visuais',
        ],
        insightTitle: 'Uso esperado',
        insightBody:
            'A linha do tempo organiza a memória clínica em ordem cronológica e facilita leitura macro do caso.',
      ),
      AppSectionDefinition(
        id: 'registros-fotograficos',
        label: 'Registros Fotográficos',
        pathSegment: 'registros-fotograficos',
        title: 'Registros Fotográficos',
        description:
            'Entrada dedicada para imagens clínicas, tags e acompanhamento visual.',
        panelTitle: 'Elementos previstos',
        panelItems: [
          'Upload e categorização por tags',
          'Visualização ampliada e carrossel de imagens',
          'Ponto de entrada para futuro mapeamento anatômico',
        ],
        insightTitle: 'Direção da V0',
        insightBody:
            'Nesta etapa o módulo serve como base visual e deve preparar a expansão para mapeamento em fases seguintes.',
      ),
    ],
  ),
  AppModuleDefinition(
    id: 'fotos-gerais',
    label: 'Fotos gerais',
    icon: Icons.photo_library_outlined,
    baseRoute: '/fotos-gerais',
    summary:
        '',
    sections: [
      AppSectionDefinition(
        id: 'galeria',
        label: 'Galeria',
        pathSegment: 'galeria',
        title: 'Galeria Geral',
        description:
            'Consulta ampla das imagens do médico, com foco em navegação visual.',
        panelTitle: 'Composição prevista',
        panelItems: [
          'Grade ou lista de imagens recentes',
          'Pré-visualização ampliada',
          'Acesso rápido ao contexto do paciente',
        ],
        insightTitle: 'Meta de usabilidade',
        insightBody:
            'Permitir busca visual rápida sem obrigar o usuário a entrar primeiro em um prontuário específico.',
      ),
      AppSectionDefinition(
        id: 'tags',
        label: 'Tags/Filtros',
        pathSegment: 'tags',
        title: 'Tags e Filtros',
        description:
            'Curadoria de etiquetas para segmentar a base de imagens e acelerar a busca.',
        panelTitle: 'Ferramentas da seção',
        panelItems: [
          'Lista de tags clínicas mais usadas',
          'Combinação de filtros por categoria',
          'Aplicação rápida sobre a galeria principal',
        ],
        insightTitle: 'Resultado esperado',
        insightBody:
            'As tags devem funcionar como operador de navegação, não apenas como metadado estático.',
      ),
    ],
  ),
  AppModuleDefinition(
    id: 'agenda',
    label: 'Agenda',
    icon: Icons.calendar_month_outlined,
    baseRoute: '/agenda',
    summary:
        '',
    sections: [
      AppSectionDefinition(
        id: 'semanal',
        label: 'Visão semanal',
        pathSegment: 'semanal',
        title: 'Agenda Semanal',
        description:
            'Grade operacional da semana com foco no ritmo diário da clínica.',
        panelTitle: 'Blocos da interface',
        panelItems: [
          'Colunas por dia da semana',
          'Leitura rápida de horários disponíveis e ocupados',
          'Abertura do paciente a partir do agendamento',
        ],
        insightTitle: 'Uso principal',
        insightBody:
            'Esta deve ser a visão de trabalho mais frequente para o acompanhamento do consultório.',
      ),
      AppSectionDefinition(
        id: 'mensal',
        label: 'Mensal',
        pathSegment: 'mensal',
        title: 'Agenda Mensal',
        description:
            'Visão consolidada do mês para distribuição de consultas e capacidade operacional.',
        panelTitle: 'Recursos centrais',
        panelItems: [
          'Calendário mensal para navegação',
          'Indicadores rápidos de ocupação',
          'Atalho para abrir períodos específicos',
        ],
        insightTitle: 'Função na navegação',
        insightBody:
            'A visão mensal serve como camada de planejamento intermediário entre a operação diária e o histórico anual.',
      ),
      AppSectionDefinition(
        id: 'anual',
        label: 'Anual',
        pathSegment: 'anual',
        title: 'Agenda Anual',
        description:
            'Panorama amplo para leitura sazonal da operação e planejamento da clínica.',
        panelTitle: 'Informações esperadas',
        panelItems: [
          'Resumo mês a mês',
          'Navegação por períodos amplos',
          'Visão de tendência e concentração de atendimentos',
        ],
        insightTitle: 'Motivo de existir',
        insightBody:
            'A visão anual é menos operacional e mais estratégica, útil para projeção e histórico.',
      ),
      AppSectionDefinition(
        id: 'agendamentos',
        label: 'Agendamentos',
        pathSegment: 'agendamentos',
        title: 'Agendamentos',
        description:
            'Entrada de novos horários e gerenciamento direto das consultas marcadas.',
        panelTitle: 'Fluxos da seção',
        panelItems: [
          'Cadastro rápido de horário e paciente',
          'Reagendamento e ajuste manual',
          'Ponto de integração com o prontuário',
        ],
        insightTitle: 'Valor para a V0',
        insightBody:
            'A seção viabiliza o uso operacional básico da agenda mesmo antes da automação mais avançada.',
      ),
    ],
  ),
];

const defaultModuleOrder = <String>['prontuarios', 'agenda', 'fotos-gerais'];

List<String> normalizeModuleOrder(List<String> order) {
  final normalized = <String>[];
  for (final item in order) {
    if (defaultModuleOrder.contains(item) && !normalized.contains(item)) {
      normalized.add(item);
    }
  }
  for (final item in defaultModuleOrder) {
    if (!normalized.contains(item)) {
      normalized.add(item);
    }
  }
  return normalized;
}

List<AppModuleDefinition> orderedModules(List<String> order) {
  final byId = {for (final module in appModules) module.id: module};
  return [
    for (final moduleId in normalizeModuleOrder(order))
      if (byId.containsKey(moduleId)) byId[moduleId]!,
  ];
}

AppModuleDefinition moduleForLocation(String location) {
  return appModules.firstWhere(
    (module) =>
        location == module.baseRoute ||
        location.startsWith('${module.baseRoute}/'),
    orElse: () => appModules.first,
  );
}

AppSectionDefinition sectionForLocation(String location) {
  final module = moduleForLocation(location);
  return module.sections.firstWhere(
    (section) => location == section.routeForModule(module.baseRoute),
    orElse: () => module.sections.first,
  );
}

String initialRouteForOrder(List<String> order) {
  return orderedModules(order).first.defaultRoute;
}

bool locationBelongsToModule(String location, String moduleBaseRoute) {
  return location == moduleBaseRoute ||
      location.startsWith('$moduleBaseRoute/');
}

bool locationRequiresSelectedPatient(String location) {
  return locationBelongsToModule(location, prontuarioModuleBaseRoute) &&
      location != prontuarioPatientSelectionRoute;
}
