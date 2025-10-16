
class ReminderData {
  final String? id;
  final String? frequency;
  final String? remainderType;
  final String? userId;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? createdAt;
  final List<String>? channels;
  final bool? enabled;
  final bool? configurable;

  ReminderData({
    this.id,
    this.frequency,
    this.remainderType,
    this.userId,
    this.startDate,
    this.endDate,
    this.createdAt,
    this.channels,
    this.enabled,
    this.configurable,
  });

  factory ReminderData.fromJson(Map<String, dynamic> json) {
    return ReminderData(
      id: json['id'] as String?,
      frequency: json['frequency'] as String?,
      remainderType: json['remainder_type'] as String?,
      userId: json['userid'] as String?,
      startDate: json['start_date'] != null ? DateTime.tryParse(json['start_date']) : null,
      endDate: json['end_date'] != null ? DateTime.tryParse(json['end_date']) : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      channels: json['channels'] != null ? List<String>.from(json['channels']) : null,
      enabled: json['enabled'] as bool?,
      configurable: json['configurable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'frequency': frequency,
      'remainder_type': remainderType,
      'userid': userId,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'channels': channels,
      'enabled': enabled,
      'configurable': configurable,
    };
  }
}