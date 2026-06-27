class PatientContext {
  const PatientContext({
    required this.id,
    required this.name,
    this.birthDate,
    this.phone,
    this.gender,
    this.medicalHistory,
    this.notes,
  });

  final String id;
  final String name;
  final DateTime? birthDate;
  final String? phone;
  final String? gender;
  final String? medicalHistory;
  final String? notes;

  factory PatientContext.fromJson(Map<String, dynamic> json) {
    return PatientContext(
      id: json['id'] as String,
      name: json['name'] as String,
      birthDate: _parseDate(json['birth_date']),
      phone: json['phone'] as String?,
      gender: json['gender'] as String?,
      medicalHistory: json['medical_history'] as String?,
      notes: json['notes'] as String?,
    );
  }

  String? get abbreviatedGender {
    final value = gender?.trim().toLowerCase();
    if (value == 'masculino' || value == 'male' || value == 'm') {
      return 'M';
    }
    if (value == 'feminino' || value == 'female' || value == 'f') {
      return 'F';
    }
    return null;
  }

  int? ageOn(DateTime referenceDate) {
    final birth = birthDate;
    if (birth == null) {
      return null;
    }
    var age = referenceDate.year - birth.year;
    final hadBirthday =
        referenceDate.month > birth.month ||
        (referenceDate.month == birth.month && referenceDate.day >= birth.day);
    if (!hadBirthday) {
      age -= 1;
    }
    return age < 0 ? null : age;
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.tryParse(value);
  }
}
