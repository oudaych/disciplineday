
class TrainingSession {
  final String day;
  final String workoutName;
  final String time;
  final bool isRestDay;
  final bool isCompleted;

  const TrainingSession({
    required this.day,
    this.workoutName = '',
    this.time = '',
    this.isRestDay = true,
    this.isCompleted = false,
  });

  TrainingSession copyWith({
    String? workoutName,
    String? time,
    bool? isRestDay,
    bool? isCompleted,
  }) {
    return TrainingSession(
      day: day,
      workoutName: workoutName ?? this.workoutName,
      time: time ?? this.time,
      isRestDay: isRestDay ?? this.isRestDay,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'workoutName': workoutName,
      'time': time,
      'isRestDay': isRestDay,
      'isCompleted': isCompleted,
    };
  }

  factory TrainingSession.fromJson(Map<String, dynamic> json) {
    return TrainingSession(
      day: json['day'] as String,
      workoutName: json['workoutName'] as String? ?? '',
      time: json['time'] as String? ?? '',
      isRestDay: json['isRestDay'] as bool? ?? true,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
