
class WorkSchedule {
  final String day;
  final bool isWorkingDay;
  final String startTime;
  final String endTime;

  const WorkSchedule({
    required this.day,
    this.isWorkingDay = false,
    this.startTime = '09:00',
    this.endTime = '17:00',
  });

  WorkSchedule copyWith({
    bool? isWorkingDay,
    String? startTime,
    String? endTime,
  }) {
    return WorkSchedule(
      day: day,
      isWorkingDay: isWorkingDay ?? this.isWorkingDay,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'isWorkingDay': isWorkingDay,
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  factory WorkSchedule.fromJson(Map<String, dynamic> json) {
    return WorkSchedule(
      day: json['day'] as String,
      isWorkingDay: json['isWorkingDay'] as bool? ?? false,
      startTime: json['startTime'] as String? ?? '09:00',
      endTime: json['endTime'] as String? ?? '17:00',
    );
  }
}
