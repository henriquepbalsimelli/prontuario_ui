import 'package:openapi/openapi.dart';

class PatientContext {
  const PatientContext({
    required this.id,
    required this.name,
    this.birthDate,
    this.phone,
    this.gender,
    this.notes,
  });

  final String id;
  final String name;
  final DateTime? birthDate;
  final String? phone;
  final String? gender;
  final String? notes;

  factory PatientContext.fromResponse(PatientResponse response) {
    return PatientContext(
      id: response.id,
      name: response.name,
      birthDate: response.birthDate?.toDateTime(),
      phone: response.phone,
      gender: response.gender,
      notes: response.notes,
    );
  }
}
