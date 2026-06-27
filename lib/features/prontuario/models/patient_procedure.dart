class PatientProcedure {
  const PatientProcedure({
    required this.id,
    required this.patientId,
    required this.title,
    this.doctorId,
    this.consultationId,
    this.procedureDate,
    this.description,
    this.notes,
    this.createdAt,
  });

  final String id;
  final String? doctorId;
  final String patientId;
  final String? consultationId;
  final DateTime? procedureDate;
  final String title;
  final String? description;
  final String? notes;
  final DateTime? createdAt;

  factory PatientProcedure.fromJson(Map<String, dynamic> json) {
    return PatientProcedure(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String?,
      patientId: json['patient_id'] as String,
      consultationId: json['consultation_id'] as String?,
      procedureDate: _parseDate(json['procedure_date']),
      title: json['title'] as String,
      description: json['description'] as String?,
      notes: json['notes'] as String?,
      createdAt: _parseDateTime(json['created_at']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}
