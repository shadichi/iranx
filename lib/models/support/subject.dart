class Subject {
  final String id;
  final String title;

  Subject({required this.id, required this.title});

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(id: json['_id'], title: json['title']);
  }
}
