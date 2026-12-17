
class WorkTask {
  final String id;
  final String title;
  final String deadline;
  final bool isCompleted;

  const WorkTask({
    required this.id,
    required this.title,
    this.deadline = '',
    this.isCompleted = false,
  });

  WorkTask copyWith({
    String? title,
    String? deadline,
    bool? isCompleted,
  }) {
    return WorkTask(
      id: id,
      title: title ?? this.title,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'deadline': deadline,
      'isCompleted': isCompleted,
    };
  }

  factory WorkTask.fromJson(Map<String, dynamic> json) {
    return WorkTask(
      id: json['id'] as String,
      title: json['title'] as String,
      deadline: json['deadline'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
