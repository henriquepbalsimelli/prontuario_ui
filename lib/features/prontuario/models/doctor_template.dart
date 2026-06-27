class DoctorTemplate {
  const DoctorTemplate({
    required this.id,
    required this.title,
    required this.type,
    required this.body,
    this.doctorId,
    this.createdAt,
  });

  final String id;
  final String? doctorId;
  final String title;
  final String type;
  final String body;
  final DateTime? createdAt;

  factory DoctorTemplate.fromJson(Map<String, dynamic> json) {
    return DoctorTemplate(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String?,
      title: json['title'] as String,
      type: json['type'] as String,
      body: json['body'] as String,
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
