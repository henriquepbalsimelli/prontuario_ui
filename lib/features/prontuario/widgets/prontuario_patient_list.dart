import 'package:flutter/material.dart';

import '../../../app/app_theme.dart';
import '../../../app/session/patient_context.dart';

class ProntuarioPatientList extends StatelessWidget {
  const ProntuarioPatientList({
    super.key,
    required this.patients,
    required this.activePatientId,
    required this.onSelectPatient,
  });

  final List<PatientContext> patients;
  final String? activePatientId;
  final ValueChanged<PatientContext> onSelectPatient;

  @override
  Widget build(BuildContext context) {
    if (patients.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: nudeAccentSoft,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: nudeAccent),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.person_search_outlined,
              size: 36,
              color: primaryBrown,
            ),
            const SizedBox(height: 12),
            Text(
              'Nenhum paciente encontrado para este filtro.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: primaryBrownDark,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: patients.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final patient = patients[index];
        return _ProntuarioPatientTile(
          patient: patient,
          isActive: patient.id == activePatientId,
          onTap: () => onSelectPatient(patient),
        );
      },
    );
  }
}

class _ProntuarioPatientTile extends StatelessWidget {
  const _ProntuarioPatientTile({
    required this.patient,
    required this.isActive,
    required this.onTap,
  });

  final PatientContext patient;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        color: isActive ? nudeAccentSoft : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isActive ? primaryBrown : nudeAccent),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: isActive ? Colors.white : nudeAccentSoft,
                  child: const Icon(Icons.person_outline, color: primaryBrown),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              patient.name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: primaryBrownDark,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          if (isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: primaryBrownDark,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Ativo',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _subtitle(),
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: nudeTextMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.chevron_right),
                  label: Text(isActive ? 'Abrir' : 'Selecionar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _subtitle() {
    final pieces = <String>[];
    if (patient.phone != null && patient.phone!.isNotEmpty) {
      pieces.add(patient.phone!);
    }
    if (patient.gender != null && patient.gender!.isNotEmpty) {
      pieces.add(patient.gender!);
    }
    if (pieces.isEmpty) {
      return 'Pronto para abrir o contexto clínico.';
    }
    return pieces.join(' • ');
  }
}
