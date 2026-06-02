import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_theme.dart';
import '../navigation/app_module_config.dart';
import '../session/app_session_controller.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.sessionController,
    required this.location,
    required this.child,
  });

  final AppSessionController sessionController;
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final modules = orderedModules(sessionController.moduleOrder);
    final activeModule = _activeModule(modules);
    final activeSection = sectionForLocation(location);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [nudeSurface, nudeAccentSoft],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                _LeftRail(
                  sessionController: sessionController,
                  activeModule: activeModule,
                  activeSectionId: activeSection.id,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _TopTabBar(
                        modules: modules,
                        activeModuleId: activeModule.id,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(36),
                            boxShadow: const [
                              BoxShadow(
                                color: shadowMedium,
                                blurRadius: 32,
                                offset: Offset(0, 16),
                              ),
                            ],
                          ),
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppModuleDefinition _activeModule(List<AppModuleDefinition> modules) {
    final current = moduleForLocation(location);
    for (final module in modules) {
      if (module.id == current.id) {
        return module;
      }
    }
    return modules.first;
  }
}

class _LeftRail extends StatelessWidget {
  const _LeftRail({
    required this.sessionController,
    required this.activeModule,
    required this.activeSectionId,
  });

  final AppSessionController sessionController;
  final AppModuleDefinition activeModule;
  final String activeSectionId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = sessionController.session;
    final patient = sessionController.selectedPatient;
    final isClinicalModule = activeModule.id == prontuarioModuleId;
    final patientActionLabel = patient == null
        ? isClinicalModule
              ? 'Selecionar paciente'
              : 'Abrir prontuário'
        : 'Trocar paciente';
    final patientActionIcon = patient == null
        ? Icons.person_search_outlined
        : Icons.swap_horiz;

    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(36),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: nudeAccentSoft,
              ),
              child: const Icon(
                Icons.person_outline,
                size: 54,
                color: primaryBrown,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Prontuário UI',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              session?.email ?? 'Sessão indisponível',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: nudeTextMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: nudeAccentSoft,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Paciente ativo',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    patient?.name ??
                        (isClinicalModule
                            ? 'Nenhum paciente selecionado'
                            : 'Sem contexto clínico ativo'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: primaryBrownDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (patient?.phone != null || patient?.gender != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      [patient?.phone, patient?.gender]
                          .whereType<String>()
                          .where((value) => value.isNotEmpty)
                          .join(' • '),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: nudeTextMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () =>
                        context.go(prontuarioPatientSelectionRoute),
                    icon: Icon(patientActionIcon),
                    label: Text(patientActionLabel),
                  ),
                  if (patient != null) ...[
                    const SizedBox(height: 4),
                    TextButton.icon(
                      onPressed: () async {
                        await sessionController.clearSelectedPatient();
                        if (context.mounted &&
                            locationRequiresSelectedPatient(
                              GoRouterState.of(context).matchedLocation,
                            )) {
                          context.go(prontuarioPatientSelectionRoute);
                        }
                      },
                      icon: const Icon(Icons.close_rounded),
                      label: const Text('Encerrar contexto'),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              activeModule.label,
              style: theme.textTheme.titleLarge?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              activeModule.summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: nudeTextMuted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final section in activeModule.sections) ...[
                      _ContextNavTile(
                        section: section,
                        selected: section.id == activeSectionId,
                        route: section.routeForModule(activeModule.baseRoute),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _openCustomizeDialog(context),
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Reordenar marcadores'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await sessionController.logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Sair'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCustomizeDialog(BuildContext context) async {
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) =>
          _ModuleOrderDialog(initialOrder: [...sessionController.moduleOrder]),
    );

    if (result == null) {
      return;
    }

    try {
      await sessionController.updateModuleOrder(result);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ordem dos marcadores salva com sucesso.'),
        ),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'A nova ordem foi salva localmente, mas falhou ao sincronizar com a API: $error',
          ),
        ),
      );
    }
  }
}

class _TopTabBar extends StatelessWidget {
  const _TopTabBar({required this.modules, required this.activeModuleId});

  final List<AppModuleDefinition> modules;
  final String activeModuleId;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: Align(
        alignment: Alignment.bottomLeft,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final module in modules) ...[
                _TopModuleTab(
                  module: module,
                  selected: module.id == activeModuleId,
                ),
                const SizedBox(width: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TopModuleTab extends StatelessWidget {
  const _TopModuleTab({required this.module, required this.selected});

  final AppModuleDefinition module;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, selected ? 0 : 8, 0),
      constraints: const BoxConstraints(minWidth: 180),
      decoration: BoxDecoration(
        color: selected ? Colors.white.withValues(alpha: 0.9) : surfaceStrong,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: selected
            ? const [
                BoxShadow(
                  color: shadowSoft,
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          onTap: () => context.go(module.defaultRoute),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  module.icon,
                  color: selected ? primaryBrownDark : nudeTextMuted,
                ),
                const SizedBox(width: 10),
                Text(
                  module.label,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: selected ? primaryBrownDark : nudeTextMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContextNavTile extends StatelessWidget {
  const _ContextNavTile({
    required this.section,
    required this.selected,
    required this.route,
  });

  final AppSectionDefinition section;
  final bool selected;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? primaryBrownDark : Colors.white.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.go(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  section.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: selected ? Colors.white : primaryBrownDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: selected ? Colors.white : nudeTextMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleOrderDialog extends StatefulWidget {
  const _ModuleOrderDialog({required this.initialOrder});

  final List<String> initialOrder;

  @override
  State<_ModuleOrderDialog> createState() => _ModuleOrderDialogState();
}

class _ModuleOrderDialogState extends State<_ModuleOrderDialog> {
  late final List<String> _items = [...widget.initialOrder];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reordenar marcadores',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: primaryBrownDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Arraste os módulos para definir a ordem dos marcadores e o módulo inicial após o login.',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: nudeTextMuted),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ReorderableListView.builder(
                  itemCount: _items.length,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) {
                        newIndex -= 1;
                      }
                      final item = _items.removeAt(oldIndex);
                      _items.insert(newIndex, item);
                    });
                  },
                  itemBuilder: (context, index) {
                    final module = appModules.firstWhere(
                      (candidate) => candidate.id == _items[index],
                    );
                    return Container(
                      key: ValueKey(module.id),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: nudeAccent),
                      ),
                      child: ListTile(
                        leading: Icon(module.icon, color: primaryBrownDark),
                        title: Text(
                          module.label,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: primaryBrownDark,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        subtitle: Text(
                          module.summary,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: nudeTextMuted),
                        ),
                        trailing: const Icon(Icons.drag_handle),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(_items),
                    child: const Text('Salvar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
