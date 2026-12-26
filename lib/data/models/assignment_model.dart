enum AssignmentType { assignment, exam, quiz, project }

class AssignmentItem {
  final String id;
  final String title;
  final String? subjectTitle;
  final DateTime dueDate;
  final AssignmentType type;
  bool isCompleted;

  AssignmentItem({
    required this.id,
    required this.title,
    this.subjectTitle,
    required this.dueDate,
    this.type = AssignmentType.assignment,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subjectTitle': subjectTitle,
    'dueDate': dueDate.toIso8601String(),
    'type': type.name,
    'isCompleted': isCompleted,
  };

  factory AssignmentItem.fromJson(Map<String, dynamic> json) => AssignmentItem(
    id: json['id'] as String,
    title: json['title'] as String,
    subjectTitle: json['subjectTitle'] as String?,
    dueDate: DateTime.parse(json['dueDate'] as String),
    type: AssignmentType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => AssignmentType.assignment,
    ),
    isCompleted: json['isCompleted'] as bool? ?? false,
  );
}
