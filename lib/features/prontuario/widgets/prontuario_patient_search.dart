import 'package:flutter/material.dart';

class ProntuarioPatientSearch extends StatelessWidget {
  const ProntuarioPatientSearch({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Buscar paciente',
        hintText: 'Digite nome, telefone ou observação',
        prefixIcon: Icon(Icons.search),
      ),
      onChanged: onChanged,
    );
  }
}
