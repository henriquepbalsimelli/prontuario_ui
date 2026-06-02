import 'package:flutter/material.dart';

import '../../app/app_theme.dart';

class PatientsPage extends StatelessWidget {
  const PatientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Prontuários',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: primaryBrownDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tela base para busca/lista de pacientes. A próxima etapa é quebrar isso em lista e detalhe do paciente com navegação lateral interna.',
            style: theme.textTheme.titleMedium?.copyWith(color: nudeTextMuted),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: nudeAccent),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Buscar paciente',
                    hintText: 'Digite o nome do paciente',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 24),
                for (final patient in const [
                  'Lara Martins',
                  'Camila Duarte',
                  'Renata Costa',
                ]) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: nudeAccentSoft,
                      child: Icon(Icons.person_outline, color: primaryBrown),
                    ),
                    title: Text(
                      patient,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: primaryBrownDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Entrada para detalhe do prontuário',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: nudeTextMuted,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                  const Divider(height: 20),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
