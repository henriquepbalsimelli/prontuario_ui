class MedicalHistory {
  const MedicalHistory({
    required this.id,
    required this.doctorId,
    required this.patientId,
    required this.body,
    this.consultationId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String doctorId;
  final String patientId;
  final String? consultationId;
  final String body;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory MedicalHistory.fromJson(Map<String, dynamic> json) {
    return MedicalHistory(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String,
      patientId: json['patient_id'] as String,
      consultationId: json['consultation_id'] as String?,
      body: json['body'] as String? ?? '',
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}
