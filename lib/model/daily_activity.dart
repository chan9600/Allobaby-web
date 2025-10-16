class DailyActivity {
  String? feeling;
  List<String>? exercises;
  int? glassOfWater;
  List<String>? medicine;
  String? bedTime;
  String? wakeupTime;
  int? sleepDuration;
  List<String>? symptoms;
  final DateTime? date;

  DailyActivity({
    this.feeling,
    this.exercises,
    this.glassOfWater,
    this.medicine,
    this.bedTime,
    this.wakeupTime,
    this.sleepDuration,
    this.symptoms,
    this.date,
  });

  factory DailyActivity.fromJson(Map<String, dynamic> json) {
    return DailyActivity(
      feeling: json['feeling'] as String?,
      exercises: (json['exercises'] as List<dynamic>?)?.map((e) => e as String).toList(),
      glassOfWater: json['glassOfWater'] as int?,
      medicine: (json['medicine'] as List<dynamic>?)?.map((e) => e as String).toList(),
      bedTime: json['bedTime'] as String?,
      wakeupTime: json['wakeupTime'] as String?,
      sleepDuration: json['sleepDuration'] as int?,
      symptoms: (json['symptoms'] as List<dynamic>?)?.map((e) => e as String).toList(),
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'feeling': feeling,
      'exercises': exercises,
      'glassOfWater': glassOfWater,
      'medicine': medicine,
      'bedTime': bedTime,
      'wakeupTime': wakeupTime,
      'sleepDuration': sleepDuration,
      'symptoms': symptoms,
    };
  }
}