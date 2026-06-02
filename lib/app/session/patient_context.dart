import 'package:openapi/openapi.dart';

class PatientContext {
  const PatientContext({
    required this.id,
    required this.name,
    this.phone,
    this.gender,
  });

  final String id;
  final String name;
  final String? phone;
  final String? gender;

  factory PatientContext.fromResponse(PatientResponse response) {
    return PatientContext(
      id: response.id,
      name: response.name,
      phone: response.phone,
      gender: response.gender,
    );
  }
}
