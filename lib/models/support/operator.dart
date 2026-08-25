class Operator {
  final String firstName;
  final String lastName;

  Operator({required this.firstName, required this.lastName});

  factory Operator.fromJson(Map<String, dynamic> json) {
    return Operator(
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
    );
  }
}
