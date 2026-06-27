class TextDocument {
  const TextDocument({
    required this.id,
    required this.patientId,
    required this.type,
    required this.title,
    required this.body,
    required this.version,
    this.doctorId,
    this.consultationId,
    this.templateId,
    this.createdAt,
  });

  final String id;
  final String? doctorId;
  final String patientId;
  final String? consultationId;
  final String? templateId;
  final String type;
  final String title;
  final String body;
  final int version;
  final DateTime? createdAt;

  factory TextDocument.fromJson(Map<String, dynamic> json) {
    return TextDocument(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String?,
      patientId: json['patient_id'] as String,
      consultationId: json['consultation_id'] as String?,
      templateId: json['template_id'] as String?,
      type: json['type'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      version: json['version'] as int? ?? 1,
      createdAt: _parseDateTime(json['created_at']),
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}
