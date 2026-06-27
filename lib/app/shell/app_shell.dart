import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app_theme.dart';
import '../navigation/app_module_config.dart';
import '../session/app_session_controller.dart';
import '../session/patient_context.dart';
import '../../features/prontuario/widgets/patient_quick_actions.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.sessionController,
    required this.location,
    required this.onNavigate,
    required this.child,
  });

  final AppSessionController sessionController;
  final String location;
  final ValueChanged<String> onNavigate;
  final Widget child;

  static const double _topTabBarHeight = 92;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _isRailCollapsed = false;
  String? _selectedSectionOverride;

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location) {
      final currentSectionId = sectionForLocation(widget.location).id;
      if (_selectedSectionOverride == currentSectionId) {
        _selectedSectionOverride = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final modules = orderedModules(widget.sessionController.moduleOrder);
    final activeModule = _activeModule(modules);
    final activeSection = _selectedSectionOverride == null
        ? sectionForLocation(widget.location)
        : activeModule.sections.firstWhere(
            (section) => section.id == _selectedSectionOverride,
            orElse: () => sectionForLocation(widget.location),
          );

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
                if (_isRailCollapsed)
                  _CollapsedRail(
                    onExpand: () {
                      setState(() => _isRailCollapsed = false);
                    },
                  )
                else
                  _LeftRail(
                    sessionController: widget.sessionController,
                    activeModule: activeModule,
                    activeSectionId: activeSection.id,
                    onNavigateToSection: _navigateToSection,
                    onCollapse: () {
                      setState(() => _isRailCollapsed = true);
                    },
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _GlobalPatientHeader(
                        sessionController: widget.sessionController,
                      ),
                      const SizedBox(height: 16),
                      _TopTabBar(
                        modules: modules,
                        activeModuleId: activeModule.id,
                      ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.88),
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(36),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: shadowMedium,
                                blurRadius: 32,
                                offset: Offset(0, 16),
                              ),
                            ],
                          ),
                          child: KeyedSubtree(
                            key: ValueKey<String>(
                              '${widget.location}::${widget.sessionController.selectedPatient?.id ?? 'sem-paciente'}',
                            ),
                            child: widget.child,
                          ),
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
    final current = moduleForLocation(widget.location);
    for (final module in modules) {
      if (module.id == current.id) {
        return module;
      }
    }
    return modules.first;
  }

  void _navigateToSection(
    AppModuleDefinition module,
    AppSectionDefinition section,
  ) {
    final route = section.routeForModule(module.baseRoute);
    if (route == widget.location) {
      return;
    }

    setState(() {
      _selectedSectionOverride = section.id;
    });
    widget.onNavigate(route);
  }
}

class _LeftRail extends StatelessWidget {
  const _LeftRail({
    required this.sessionController,
    required this.activeModule,
    required this.activeSectionId,
    required this.onNavigateToSection,
    required this.onCollapse,
  });

  final AppSessionController sessionController;
  final AppModuleDefinition activeModule;
  final String activeSectionId;
  final void Function(AppModuleDefinition, AppSectionDefinition)
  onNavigateToSection;
  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Recolher menu',
                onPressed: onCollapse,
                icon: const Icon(Icons.menu_open_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              activeModule.label,
              style: theme.textTheme.titleLarge?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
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
                        onTap: () => onNavigateToSection(activeModule, section),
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

class _GlobalPatientHeader extends StatefulWidget {
  const _GlobalPatientHeader({required this.sessionController});

  final AppSessionController sessionController;

  @override
  State<_GlobalPatientHeader> createState() => _GlobalPatientHeaderState();
}

class _GlobalPatientHeaderState extends State<_GlobalPatientHeader> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _isSearching = false;
  bool _showDropdown = false;
  String? _searchError;
  List<PatientContext> _results = const [];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.sessionController.selectedPatient;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: shadowSoft, blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 900;
          final patientSection = _SelectedPatientPanel(
            sessionController: widget.sessionController,
            patient: patient,
            onClear: patient == null ? null : _clearSelectedPatient,
          );
          final searchSection = _PatientSearchField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            isSearching: _isSearching,
            showDropdown: _showDropdown,
            searchError: _searchError,
            results: _results,
            activePatientId: patient?.id,
            onSubmitted: _runSearch,
            onSelectPatient: _selectPatient,
          );

          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                patientSection,
                const SizedBox(height: 14),
                searchSection,
              ],
            );
          }

          return Row(
            children: [
              SizedBox(width: 320, child: patientSection),
              Container(
                width: 1,
                height: 52,
                margin: const EdgeInsets.symmetric(horizontal: 18),
                color: nudeAccent,
              ),
              Expanded(child: searchSection),
            ],
          );
        },
      ),
    );
  }

  Future<void> _runSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _showDropdown = false;
        _searchError = null;
        _results = const [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _showDropdown = true;
      _searchError = null;
      _results = const [];
    });

    try {
      final results = await widget.sessionController.searchPatientsByName(
        query,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isSearching = false;
        _showDropdown = true;
        _results = results;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSearching = false;
        _showDropdown = true;
        _searchError = error.toString();
        _results = const [];
      });
    }
  }

  Future<void> _selectPatient(PatientContext patient) async {
    if (widget.sessionController.selectedPatient?.id == patient.id) {
      _resetSearch(closeMenu: true);
      return;
    }

    await widget.sessionController.selectPatient(patient);
    if (!mounted) {
      return;
    }
    _resetSearch(closeMenu: true);
  }

  Future<void> _clearSelectedPatient() async {
    await widget.sessionController.clearSelectedPatient();
  }

  void _resetSearch({required bool closeMenu}) {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _isSearching = false;
      _showDropdown = false;
      _searchError = null;
      _results = const [];
    });
    if (!closeMenu) {
      _showDropdown = true;
    }
  }
}

class _SelectedPatientPanel extends StatelessWidget {
  const _SelectedPatientPanel({
    required this.sessionController,
    required this.patient,
    required this.onClear,
  });

  final AppSessionController sessionController;
  final PatientContext? patient;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final age = patient?.ageOn(DateTime.now());
    final subtitle = [
      if (age != null) '$age anos',
      patient?.abbreviatedGender,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' • ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Paciente ativo',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: nudeTextMuted),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                patient?.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: primaryBrownDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (patient != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Encerrar contexto',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ],
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
        if (patient != null) ...[
          const SizedBox(height: 12),
          PatientQuickActionsRow(
            sessionController: sessionController,
            patient: patient!,
            compact: true,
            iconOnly: true,
          ),
        ],
      ],
    );
  }
}

class _PatientSearchField extends StatelessWidget {
  const _PatientSearchField({
    required this.controller,
    required this.focusNode,
    required this.isSearching,
    required this.showDropdown,
    required this.searchError,
    required this.results,
    required this.activePatientId,
    required this.onSubmitted,
    required this.onSelectPatient,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSearching;
  final bool showDropdown;
  final String? searchError;
  final List<PatientContext> results;
  final String? activePatientId;
  final VoidCallback onSubmitted;
  final ValueChanged<PatientContext> onSelectPatient;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => onSubmitted(),
          decoration: InputDecoration(
            hintText: 'Buscar paciente por nome',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'Buscar paciente',
              onPressed: onSubmitted,
              icon: const Icon(Icons.search),
            ),
          ),
        ),
        if (showDropdown) ...[
          const SizedBox(height: 10),
          _SearchDropdown(
            isSearching: isSearching,
            searchError: searchError,
            results: results,
            activePatientId: activePatientId,
            onSelectPatient: onSelectPatient,
          ),
        ],
      ],
    );
  }
}

class _SearchDropdown extends StatelessWidget {
  const _SearchDropdown({
    required this.isSearching,
    required this.searchError,
    required this.results,
    required this.activePatientId,
    required this.onSelectPatient,
  });

  final bool isSearching;
  final String? searchError;
  final List<PatientContext> results;
  final String? activePatientId;
  final ValueChanged<PatientContext> onSelectPatient;

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (isSearching) {
      child = const Padding(
        padding: EdgeInsets.all(18),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (searchError != null) {
      child = Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          searchError!,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: errorText),
        ),
      );
    } else if (results.isEmpty) {
      child = Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          'Nenhum paciente encontrado.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
        ),
      );
    } else {
      child = ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 360),
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: results.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final patient = results[index];
            final isActive = patient.id == activePatientId;
            final subtitle = [patient.phone, patient.gender]
                .whereType<String>()
                .where((value) => value.isNotEmpty)
                .join(' • ');

            return ListTile(
              dense: true,
              title: Text(
                patient.name,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              subtitle: subtitle.isEmpty ? null : Text(subtitle),
              trailing: isActive
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: successSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: successBorder),
                      ),
                      child: Text(
                        'Paciente ativo',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    )
                  : null,
              onTap: () => onSelectPatient(patient),
            );
          },
        ),
      );
    }

    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: nudeAccent),
        ),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class _CollapsedRail extends StatelessWidget {
  const _CollapsedRail({required this.onExpand});

  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            IconButton.filledTonal(
              tooltip: 'Abrir menu',
              onPressed: onExpand,
              icon: const Icon(Icons.menu_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopTabBar extends StatelessWidget {
  const _TopTabBar({required this.modules, required this.activeModuleId});

  final List<AppModuleDefinition> modules;
  final String activeModuleId;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppShell._topTabBarHeight,
      child: Align(
        alignment: Alignment.bottomLeft,
        child: ClipRect(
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
      constraints: const BoxConstraints(minWidth: 220, minHeight: 56),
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
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  module.icon,
                  size: 22,
                  color: selected ? primaryBrownDark : nudeTextMuted,
                ),
                const SizedBox(width: 8),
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
    required this.onTap,
  });

  final AppSectionDefinition section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? primaryBrownDark : Colors.white.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: ValueKey<String>('section-nav-${section.id}'),
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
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
