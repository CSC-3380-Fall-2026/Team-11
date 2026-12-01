class BodyMetrics {
  final String id;
  final DateTime date;
  final double weight; // in lbs or kg

  // Optional circumferences (in inches or cm)
  final double? waist;
  final double? hips;
  final double? thighs;
  final double? biceps;
  final String? notes;

  BodyMetrics({
    required this.id,
    required this.date,
    required this.weight,
    this.waist,
    this.hips,
    this.thighs,
    this.biceps,
    this.notes,
  });

  String get formattedDate {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final y = date.year.toString();
    return "$m-$d-$y";
  }

  // Check if user included any measurements on this entry
  bool get hasMeasurements =>
      waist != null || hips != null || thighs != null || biceps != null;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'weight': weight,
      'waist': waist,
      'hips': hips,
      'thighs': thighs,
      'biceps': biceps,
      'notes': notes,
    };
  }

  factory BodyMetrics.fromMap(String id, Map<String, dynamic> map) {
    return BodyMetrics(
      id: id,
      date: map['date'] != null
          ? DateTime.tryParse(map['date']) ?? DateTime.now()
          : DateTime.now(),
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      waist: (map['waist'] as num?)?.toDouble(),
      hips: (map['hips'] as num?)?.toDouble(),
      thighs: (map['thighs'] as num?)?.toDouble(),
      biceps: (map['biceps'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
    );
  }
}