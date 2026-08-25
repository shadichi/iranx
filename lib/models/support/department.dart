// Project imports:
import 'subject.dart';

class Department {
  final String id;
  final String title;
  final int order;
  final List<Subject> subjects;

  Department({
    required this.id,
    required this.title,
    required this.order,
    required this.subjects,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['_id'],
      title: json['title'],
      order: json['order'],
      subjects: List<Subject>.from(
        json['ticket_subjects'].map((x) => Subject.fromJson(x)),
      ),
    );
  }
}
