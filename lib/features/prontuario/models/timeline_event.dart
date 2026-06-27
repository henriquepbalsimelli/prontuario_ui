class TimelineEvent {
  const TimelineEvent({
    required this.id,
    required this.sourceType,
    required this.title,
    required this.sourceId,
    this.occurredAt,
    this.summary,
    this.consultationId,
  });

  final String id;
  final String sourceType;
  final DateTime? occurredAt;
  final String title;
  final String? summary;
  final String? consultationId;
  final String sourceId;

  bool get isConsultation => sourceType == 'consultation';
  bool get isProcedure => sourceType == 'procedure';

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      id: json['id'] as String,
      sourceType: json['source_type'] as String,
      occurredAt: _parseDate(json['occurred_at']),
      title: json['title'] as String,
      summary: json['summary'] as String?,
      consultationId: json['consultation_id'] as String?,
      sourceId: json['source_id'] as String,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}
